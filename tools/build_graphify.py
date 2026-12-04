#!/usr/bin/env python3
"""Construye el grafo de conocimiento de Parche Fighter usando la API de Graphify.

Graphify no incluye parser AST nativo para GDScript (.gd) ni escenas Godot (.tscn),
e intenta escanear miles de sprites PNG en assets/. Este script extrae de forma
determinística (sin LLM) la arquitectura real de código y escenas del proyecto y la
alimenta al pipeline nativo de Graphify (build, cluster, analyze, diagnostics,
report, export JSON + HTML) para generar graphify-out/.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.diagnostics import diagnose_extraction, format_diagnostic_report
from graphify.export import to_html, to_json
from graphify.report import generate

SCAN_DIRS = ("autoloads", "characters", "core", "data", "scenes", "stages", "tests", "ui")
IGNORE_PARTS = {".godot", "builds", "graphify-out", "referencias_personajes", "assets", ".git", "__pycache__"}

# Clases base nativas de Godot: omitidas como nodos para no crear "God Nodes" artificiales.
GODOT_BUILTIN_CLASSES = frozenset({
    "Object", "RefCounted", "Resource", "Node", "Node2D", "Node3D", "CanvasItem",
    "CanvasLayer", "Control", "Container", "BoxContainer", "HBoxContainer", "VBoxContainer",
    "GridContainer", "MarginContainer", "PanelContainer", "CenterContainer", "ScrollContainer",
    "Panel", "Label", "RichTextLabel", "Button", "TextureButton", "CheckButton", "CheckBox",
    "OptionButton", "LineEdit", "TextEdit", "ProgressBar", "TextureProgressBar",
    "TextureRect", "ColorRect", "NinePatchRect", "Sprite2D", "AnimatedSprite2D",
    "CharacterBody2D", "RigidBody2D", "StaticBody2D", "Area2D", "CollisionShape2D",
    "Camera2D", "Parallax2D", "AudioStreamPlayer", "Timer", "Tween", "SceneTree",
    "PackedScene", "Texture2D", "StyleBoxFlat", "StyleBoxTexture", "SpriteFrames",
    "ShaderMaterial", "CanvasItemMaterial", "CPUParticles2D", "GPUParticles2D",
    "HTTPRequest", "ENetMultiplayerPeer", "InputEvent", "InputEventKey",
})

# Prioridad para colapsar aristas repetidas entre el mismo par (u, v) en grafo no dirigido.
RELATION_PRIORITY = {
    "attaches_script": 100,
    "instances_scene": 95,
    "changes_scene": 90,
    "inherits": 85,
    "contains": 80,
    "loads": 70,
    "calls": 60,
    "uses_autoload": 50,
    "references_class": 40,
}

FUNC_DEF_RE = re.compile(r"^(static\s+)?func\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(")
SIGNAL_DEF_RE = re.compile(r"^signal\s+([A-Za-z_][A-Za-z0-9_]*)")
CLASS_NAME_RE = re.compile(r"^class_name\s+([A-Za-z_][A-Za-z0-9_]*)", re.MULTILINE)
EXTENDS_STR_RE = re.compile(r'^extends\s+"(res://[^"]+)"', re.MULTILINE)
EXTENDS_IDENT_RE = re.compile(r"^extends\s+([A-Za-z_][A-Za-z0-9_]*)", re.MULTILINE)
RES_PRELOAD_RE = re.compile(r'(?:preload|load)\(\s*["\'](res://[^"\']+\.(?:gd|tscn))["\']\s*\)')
SCENE_CHANGE_RE = re.compile(
    r'(?:change_scene_to_file|change_scene|transition_to)\(\s*["\'](res://[^"\']+\.tscn)["\']'
)
EXT_RESOURCE_RE = re.compile(
    r'\[ext_resource[^\]]*type="(Script|PackedScene)"[^\]]*path="(res://[^"]+)"'
)
STRING_LITERAL_RE = re.compile(r'"""[\s\S]*?"""|\'\'\'[\s\S]*?\'\'\'|"[^"\n]*"|\'[^\'\n]*\'')
CALL_QUALIFIED_RE = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*)\.([A-Za-z_][A-Za-z0-9_]*)\s*\(")
LOCAL_CALL_RE = re.compile(r"(?<![.\w])([A-Za-z_][A-Za-z0-9_]*)\s*\(")
WORD_TOKEN_RE = re.compile(r"\b([A-Z][A-Za-z0-9_]*)\b")


def normalize_id(rel_path: str, symbol: str | None = None) -> str:
    """Genera un ID estable compatible con Graphify a partir de ruta y símbolo."""
    base = re.sub(r"[^a-zA-Z0-9]+", "_", rel_path).strip("_").lower()
    if symbol:
        sym = re.sub(r"[^a-zA-Z0-9]+", "_", symbol).strip("_").lower()
        return f"{base}__{sym}"
    return base


def strip_comments_preserving_strings(line: str) -> str:
    """Elimina comentarios `#` fuera de comillas en una línea de GDScript."""
    in_single = False
    in_double = False
    escaped = False
    for idx, ch in enumerate(line):
        if escaped:
            escaped = False
            continue
        if ch == "\\":
            escaped = True
            continue
        if ch == '"' and not in_single:
            in_double = not in_double
        elif ch == "'" and not in_double:
            in_single = not in_single
        elif ch == "#" and not in_single and not in_double:
            return line[:idx]
    return line


def strip_code_noise(lines: list[str]) -> str:
    """Quita comentarios y literales de cadena para analizar llamadas sin falsos positivos."""
    cleaned = [strip_comments_preserving_strings(line) for line in lines]
    return STRING_LITERAL_RE.sub(" ", "\n".join(cleaned))


def res_to_rel(res_path: str) -> str:
    """Convierte `res://ruta/al/archivo` a ruta relativa POSIX."""
    return res_path[6:] if res_path.startswith("res://") else res_path


def parse_project_godot(root: Path) -> tuple[dict[str, str], str | None]:
    """Extrae `[autoload]` y `run/main_scene` desde `project.godot`."""
    godot_cfg = root / "project.godot"
    if not godot_cfg.is_file():
        return {}, None

    autoloads: dict[str, str] = {}
    main_scene: str | None = None
    section = ""
    for raw_line in godot_cfg.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw_line.strip()
        if not line or line.startswith(";"):
            continue
        if line.startswith("[") and line.endswith("]"):
            section = line[1:-1].strip()
            continue
        if section == "application" and line.startswith("run/main_scene="):
            m = re.search(r'"(res://[^"]+\.tscn)"', line)
            if m:
                main_scene = res_to_rel(m.group(1))
        elif section == "autoload" and "=" in line:
            name, val = line.split("=", 1)
            name = name.strip()
            m = re.search(r'"\*?(res://[^"]+)"', val)
            if m:
                autoloads[name] = res_to_rel(m.group(1))
    return autoloads, main_scene


def collect_project_files(root: Path, include_tools: bool = False) -> tuple[list[Path], list[Path]]:
    """Recolecta `.gd` y `.tscn` relevantes sin entrar en `assets/` ni artefactos."""
    gd_files: list[Path] = []
    tscn_files: list[Path] = []
    dirs_to_scan = list(SCAN_DIRS) + (["tools"] if include_tools else [])

    for root_file in root.iterdir():
        if root_file.is_file():
            if root_file.suffix == ".gd":
                gd_files.append(root_file)
            elif root_file.suffix == ".tscn":
                tscn_files.append(root_file)

    for folder in dirs_to_scan:
        base = root / folder
        if not base.is_dir():
            continue
        for p in base.rglob("*"):
            if not p.is_file() or any(part in IGNORE_PARTS for part in p.parts):
                continue
            if p.suffix == ".gd":
                gd_files.append(p)
            elif p.suffix == ".tscn":
                tscn_files.append(p)

    return sorted(set(gd_files)), sorted(set(tscn_files))


def parse_gd_structure(root: Path, gd_files: list[Path]) -> dict[str, dict[str, Any]]:
    """Primera pasada: indexa scripts, `class_name`, señales y funciones por archivo."""
    parsed: dict[str, dict[str, Any]] = {}
    for path in gd_files:
        rel = path.relative_to(root).as_posix()
        text = path.read_text(encoding="utf-8", errors="replace")
        lines = text.splitlines()

        class_match = CLASS_NAME_RE.search(text)
        cls_name = class_match.group(1) if class_match else None
        script_id = normalize_id(rel)
        display_name = cls_name if cls_name else path.name

        functions: list[dict[str, Any]] = []
        signals: list[dict[str, Any]] = []
        current_fn: dict[str, Any] | None = None

        for idx, raw in enumerate(lines, start=1):
            stripped = raw.strip()
            if not stripped or stripped.startswith("#"):
                continue

            is_top_level = not raw[:1].isspace()
            if is_top_level:
                fn_m = FUNC_DEF_RE.match(stripped)
                if fn_m:
                    if current_fn is not None:
                        current_fn["end_line"] = idx - 1
                        functions.append(current_fn)
                    fn_name = fn_m.group(2)
                    current_fn = {
                        "name": fn_name,
                        "id": normalize_id(rel, f"fn_{fn_name}"),
                        "start_line": idx,
                        "end_line": len(lines),
                        "lines": [raw],
                    }
                    continue

                sig_m = SIGNAL_DEF_RE.match(stripped)
                if sig_m:
                    if current_fn is not None:
                        current_fn["end_line"] = idx - 1
                        functions.append(current_fn)
                        current_fn = None
                    sig_name = sig_m.group(1)
                    signals.append({
                        "name": sig_name,
                        "id": normalize_id(rel, f"sig_{sig_name}"),
                        "line": idx,
                    })
                    continue

                if re.match(r"^(var|const|enum|@onready|@export|class_name|extends)\b", stripped):
                    if current_fn is not None:
                        current_fn["end_line"] = idx - 1
                        functions.append(current_fn)
                        current_fn = None
                    continue

            if current_fn is not None:
                current_fn["lines"].append(raw)

        if current_fn is not None:
            current_fn["end_line"] = len(lines)
            functions.append(current_fn)

        parsed[rel] = {
            "rel": rel,
            "id": script_id,
            "class_name": cls_name,
            "label": f"{cls_name} ({path.name})" if cls_name else rel,
            "short_label": display_name,
            "text": text,
            "lines": lines,
            "functions": functions,
            "signals": signals,
        }
    return parsed


def build_extraction(root: Path, gd_files: list[Path], tscn_files: list[Path]) -> tuple[dict[str, Any], dict[str, Any]]:
    """Genera el diccionario de extracción (`nodes`, `edges`) y un `detect` compatible."""
    autoloads, main_scene = parse_project_godot(root)
    scripts = parse_gd_structure(root, gd_files)

    nodes_by_id: dict[str, dict[str, Any]] = {}
    class_to_rel: dict[str, str] = {}
    scene_attached_script: dict[str, str] = {}
    word_count = 0

    def add_node(node: dict[str, Any]) -> None:
        nodes_by_id.setdefault(node["id"], node)

    # 1. Nodos de escenas .tscn
    tscn_texts: dict[str, str] = {}
    for path in tscn_files:
        rel = path.relative_to(root).as_posix()
        txt = path.read_text(encoding="utf-8", errors="replace")
        tscn_texts[rel] = txt
        word_count += len(txt.split())
        scene_id = normalize_id(rel)
        add_node({
            "id": scene_id,
            "label": rel,
            "file_type": "code",
            "source_file": rel,
            "source_location": "L1",
            "_origin": "ast",
        })
        for m in EXT_RESOURCE_RE.finditer(txt):
            if m.group(1) == "Script" and rel not in scene_attached_script:
                res_rel = res_to_rel(m.group(2))
                if res_rel in scripts:
                    scene_attached_script[rel] = res_rel

    # 2. Nodos de scripts, funciones y señales
    fn_index: dict[str, dict[str, str]] = {}
    for rel, info in scripts.items():
        word_count += len(info["text"].split())
        if info["class_name"]:
            class_to_rel[info["class_name"]] = rel
        add_node({
            "id": info["id"],
            "label": info["label"],
            "file_type": "code",
            "source_file": rel,
            "source_location": "L1",
            "_origin": "ast",
        })
        fn_map: dict[str, str] = {}
        for fn in info["functions"]:
            fn_map[fn["name"]] = fn["id"]
            add_node({
                "id": fn["id"],
                "label": f"{info['short_label']}.{fn['name']}()",
                "file_type": "code",
                "source_file": rel,
                "source_location": f"L{fn['start_line']}",
                "_origin": "ast",
            })
        for sig in info["signals"]:
            add_node({
                "id": sig["id"],
                "label": f"{info['short_label']}.signal {sig['name']}",
                "file_type": "code",
                "source_file": rel,
                "source_location": f"L{sig['line']}",
                "_origin": "ast",
            })
        fn_index[rel] = fn_map

    # Mapa de nombre de autoload -> script .gd destino (directo o vía su .tscn)
    autoload_targets: dict[str, str] = {}
    for auto_name, auto_rel in autoloads.items():
        if auto_rel in scripts:
            autoload_targets[auto_name] = auto_rel
        elif auto_rel in scene_attached_script:
            autoload_targets[auto_name] = scene_attached_script[auto_rel]
        elif auto_rel in tscn_texts:
            autoload_targets[auto_name] = auto_rel

    # Aristas deduplicadas por par no-dirigido para evitar colapsos en Graph
    best_edges: dict[tuple[str, str], dict[str, Any]] = {}

    def add_edge(
        source: str,
        target: str,
        relation: str,
        source_file: str,
        source_location: str,
        context: str,
    ) -> None:
        if source == target:
            return
        if source not in nodes_by_id or target not in nodes_by_id:
            return
        pair = (source, target) if source < target else (target, source)
        prio = RELATION_PRIORITY.get(relation, 10)
        existing = best_edges.get(pair)
        if existing is not None and RELATION_PRIORITY.get(existing["relation"], 10) >= prio:
            return
        best_edges[pair] = {
            "source": source,
            "target": target,
            "relation": relation,
            "context": context,
            "confidence": "EXTRACTED",
            "source_file": source_file,
            "source_location": source_location,
            "weight": 1.0,
            "_origin": "ast",
        }

    # 3. Aristas de escenas .tscn -> scripts y subescenas
    for rel, txt in tscn_texts.items():
        scene_id = normalize_id(rel)
        for m in EXT_RESOURCE_RE.finditer(txt):
            kind, target_rel = m.group(1), res_to_rel(m.group(2))
            target_id = normalize_id(target_rel)
            if kind == "Script":
                add_edge(scene_id, target_id, "attaches_script", rel, "L1", "tscn Script")
            elif kind == "PackedScene":
                add_edge(scene_id, target_id, "instances_scene", rel, "L1", "tscn PackedScene")

    # 4. Aristas de scripts .gd
    for rel, info in scripts.items():
        script_id = info["id"]
        fn_map = fn_index[rel]

        # Contención de funciones y señales
        for fn in info["functions"]:
            add_edge(script_id, fn["id"], "contains", rel, f"L{fn['start_line']}", "def")
        for sig in info["signals"]:
            add_edge(script_id, sig["id"], "contains", rel, f"L{sig['line']}", "signal")

        # Herencia interna (ignorando clases nativas de Godot)
        ext_str_m = EXTENDS_STR_RE.search(info["text"])
        if ext_str_m:
            base_rel = res_to_rel(ext_str_m.group(1))
            add_edge(script_id, normalize_id(base_rel), "inherits", rel, "L1", "extends")
        else:
            ext_id_m = EXTENDS_IDENT_RE.search(info["text"])
            if ext_id_m:
                base_cls = ext_id_m.group(1)
                if base_cls not in GODOT_BUILTIN_CLASSES and base_cls in class_to_rel:
                    add_edge(
                        script_id,
                        normalize_id(class_to_rel[base_cls]),
                        "inherits",
                        rel,
                        "L1",
                        f"extends {base_cls}",
                    )

        # Constantes preload/load a nivel de archivo (cabecera antes de funciones)
        for line_no, raw in enumerate(info["lines"], start=1):
            clean = strip_comments_preserving_strings(raw)
            for m in RES_PRELOAD_RE.finditer(clean):
                target_rel = res_to_rel(m.group(1))
                add_edge(script_id, normalize_id(target_rel), "loads", rel, f"L{line_no}", "preload/load")

        # Relaciones por función
        for fn in info["functions"]:
            fn_id = fn["id"]
            loc = f"L{fn['start_line']}"
            raw_body = "\n".join(fn["lines"])
            body_clean = strip_code_noise(fn["lines"])

            # Transiciones de escena dentro de la función
            for m in SCENE_CHANGE_RE.finditer(raw_body):
                target_rel = res_to_rel(m.group(1))
                add_edge(fn_id, normalize_id(target_rel), "changes_scene", rel, loc, "change_scene")

            # preload/load dentro de la función
            for m in RES_PRELOAD_RE.finditer(raw_body):
                target_rel = res_to_rel(m.group(1))
                add_edge(fn_id, normalize_id(target_rel), "loads", rel, loc, "preload/load")

            # Llamadas calificadas: Autoload.fn(), ClassName.fn()
            for m in CALL_QUALIFIED_RE.finditer(body_clean):
                qualifier, method = m.group(1), m.group(2)
                if qualifier in autoload_targets:
                    target_rel = autoload_targets[qualifier]
                    target_fn_id = fn_index.get(target_rel, {}).get(method)
                    if target_fn_id:
                        add_edge(fn_id, target_fn_id, "calls", rel, loc, f"{qualifier}.{method}")
                    else:
                        add_edge(fn_id, normalize_id(target_rel), "uses_autoload", rel, loc, qualifier)
                elif qualifier in class_to_rel and qualifier != info["class_name"]:
                    target_rel = class_to_rel[qualifier]
                    target_fn_id = fn_index.get(target_rel, {}).get(method)
                    if target_fn_id:
                        add_edge(fn_id, target_fn_id, "calls", rel, loc, f"{qualifier}.{method}")
                    else:
                        add_edge(fn_id, normalize_id(target_rel), "references_class", rel, loc, qualifier)

            # Referencias de autoload o clases sin llamada directa a método
            for m in WORD_TOKEN_RE.finditer(body_clean):
                tok = m.group(1)
                if tok in autoload_targets and autoload_targets[tok] != rel:
                    add_edge(fn_id, normalize_id(autoload_targets[tok]), "uses_autoload", rel, loc, tok)
                elif tok in class_to_rel and class_to_rel[tok] != rel:
                    add_edge(fn_id, normalize_id(class_to_rel[tok]), "references_class", rel, loc, tok)

            # Llamadas locales entre funciones del mismo archivo
            for m in LOCAL_CALL_RE.finditer(body_clean):
                callee = m.group(1)
                if callee != fn["name"] and callee in fn_map:
                    add_edge(fn_id, fn_map[callee], "calls", rel, loc, f"local {callee}")

    # Conectar escena principal con GameState si existe
    if main_scene and "GameState" in autoload_targets:
        add_edge(
            normalize_id(main_scene),
            normalize_id(autoload_targets["GameState"]),
            "uses_autoload",
            "project.godot",
            "L1",
            "run/main_scene",
        )

    all_rel_files = sorted(list(scripts.keys()) + list(tscn_texts.keys()))
    extraction = {
        "nodes": list(nodes_by_id.values()),
        "edges": list(best_edges.values()),
        "hyperedges": [],
        "input_tokens": 0,
        "output_tokens": 0,
    }
    detection = {
        "total_files": len(all_rel_files),
        "total_words": word_count,
        "files": {"code": all_rel_files},
        "skipped_sensitive": [],
        "unclassified": [],
    }
    return extraction, detection


def label_communities(G: Any, communities: dict[int, list[str]]) -> dict[int, str]:
    """Asigna nombres de dominio legibles a cada comunidad según sus archivos y nodos."""
    domain_names = {
        "core/fighter": "Luchador y Movimientos",
        "core/combat": "Combate, Trampas y Auras",
        "core/match": "Controlador de Combate",
        "ui": "Interfaz y Menús",
        "scenes": "Escenas Godot",
        "data/story": "Historia y Libros",
        "data/arcade": "Torre Arcade",
        "data/tournament": "Torneo y Llaves",
        "autoloads": "Autoloads y Estado Global",
        "characters": "Roster y Personajes",
        "stages": "Escenarios y Capas",
        "tests": "Pruebas Automáticas",
    }

    used_counts: Counter[str] = Counter()
    labels: dict[int, str] = {}

    for cid, node_ids in sorted(communities.items()):
        bucket_counts: Counter[str] = Counter()
        best_node = ""
        best_deg = -1
        for nid in node_ids:
            data = G.nodes[nid]
            src = str(data.get("source_file", ""))
            matched = "Módulo"
            for prefix in sorted(domain_names.keys(), key=len, reverse=True):
                if src.startswith(prefix + "/") or src == prefix:
                    matched = domain_names[prefix]
                    break
            bucket_counts[matched] += 1
            deg = G.degree(nid)
            if deg > best_deg:
                best_deg = deg
                best_node = str(data.get("label", nid)).split(" (")[0].split(".")[0]

        base = bucket_counts.most_common(1)[0][0] if bucket_counts else f"Comunidad {cid}"
        if base in used_counts and best_node:
            candidate = f"{base}: {best_node}"
        else:
            candidate = base
        used_counts[candidate] += 1
        if used_counts[candidate] > 1:
            candidate = f"{candidate} #{used_counts[candidate]}"
        labels[cid] = candidate
    return labels


def write_utf8_nobom(path: Path, content: str) -> None:
    """Escribe texto UTF-8 sin BOM (compatible con PowerShell 5.1 y hooks)."""
    path.write_bytes(content.encode("utf-8"))


def main() -> int:
    parser = argparse.ArgumentParser(description="Genera el grafo Graphify de Parche Fighter.")
    parser.add_argument("--include-tools", action="store_true", help="Incluir scripts en tools/")
    parser.add_argument("--no-viz", action="store_true", help="Omitir generación de graph.html")
    args = parser.parse_args()

    root = Path(__file__).resolve().parent.parent
    out_dir = root / "graphify-out"
    out_dir.mkdir(parents=True, exist_ok=True)

    # Registrar intérprete y raíz para compatibilidad con subcomandos de /graphify
    write_utf8_nobom(out_dir / ".graphify_python", sys.executable)
    write_utf8_nobom(out_dir / ".graphify_root", str(root))

    gd_files, tscn_files = collect_project_files(root, include_tools=args.include_tools)
    extraction, detection = build_extraction(root, gd_files, tscn_files)

    diag = diagnose_extraction(extraction, directed=False, root=str(root))
    print(format_diagnostic_report(diag))
    if diag.get("dangling_endpoint_edges", 0) or diag.get("missing_endpoint_edges", 0):
        print("ERROR: se detectaron aristas colgantes o faltantes.", file=sys.stderr)
        return 1

    G = build_from_json(extraction, root=str(root), directed=False)
    if G.number_of_nodes() == 0:
        print("ERROR: el grafo resultó vacío.", file=sys.stderr)
        return 1

    communities = cluster(G)
    cohesion = score_all(G, communities)
    labels = label_communities(G, communities)
    gods = god_nodes(G)
    surprises = surprising_connections(G, communities)
    questions = suggest_questions(G, communities, labels)

    wrote_json = to_json(
        G,
        communities,
        str(out_dir / "graph.json"),
        community_labels=labels,
        force=True,
    )
    if not wrote_json:
        print("ERROR: no se pudo escribir graphify-out/graph.json", file=sys.stderr)
        return 1

    write_utf8_nobom(
        out_dir / ".graphify_labels.json",
        json.dumps({str(k): v for k, v in labels.items()}, indent=2, ensure_ascii=False),
    )

    tokens = {"input": 0, "output": 0}
    report_md = generate(
        G,
        communities,
        cohesion,
        labels,
        gods,
        surprises,
        detection,
        tokens,
        str(root),
        suggested_questions=questions,
    )
    write_utf8_nobom(out_dir / "GRAPH_REPORT.md", report_md)

    if not args.no_viz:
        to_html(
            G,
            communities,
            str(out_dir / "graph.html"),
            community_labels=labels,
            node_limit=5000,
        )

    print(
        f"Graphify listo: {len(gd_files)} .gd + {len(tscn_files)} .tscn -> "
        f"{G.number_of_nodes()} nodos, {G.number_of_edges()} aristas, {len(communities)} comunidades"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
