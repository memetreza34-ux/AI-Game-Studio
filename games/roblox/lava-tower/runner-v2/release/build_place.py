import argparse
import tempfile
from pathlib import Path
from xml.etree import ElementTree as ET


RELEASE = Path(__file__).resolve().parent
SHARED = RELEASE.parent / "src" / "shared"


def item_at(parent, path):
    for name in path:
        parent = next(
            (item for item in parent.findall("Item") if item.findtext("Properties/string[@name='Name']") == name),
            None,
        )
        if parent is None:
            raise ValueError(f"Missing Roblox object: {'.'.join(path)}")
    return parent


def ensure_item(parent, name, class_name, *, create=False):
    try:
        item = item_at(parent, (name,))
    except ValueError:
        if not create:
            raise
        item = ET.SubElement(parent, "Item", {"class": class_name, "referent": f"RBXCourseRelease{name}"})
        props = ET.SubElement(item, "Properties")
        ET.SubElement(props, "string", {"name": "Name"}).text = name
    if item.get("class") != class_name:
        raise ValueError(f"{name}: expected {class_name}, found {item.get('class')}")
    return item


def install_script(parent, name, kind, source, *, create=False):
    item = ensure_item(parent, name, kind, create=create)
    properties = item.find("Properties")
    field = properties.find("ProtectedString[@name='Source']")
    if field is None:
        field = ET.SubElement(properties, "ProtectedString", {"name": "Source"})
    field.text = source.read_text(encoding="utf-8")


def build(source, output):
    if source.suffix.lower() != ".rbxlx" or output.suffix.lower() != ".rbxlx":
        raise ValueError("Die Eingabe und Ausgabe müssen .rbxlx-Dateien sein.")
    if source.resolve() == output.resolve():
        raise ValueError("Die Ausgabe braucht einen eigenen Dateinamen.")
    ET.register_namespace("xsi", "http://www.w3.org/2001/XMLSchema-instance")
    tree = ET.parse(source)
    root = tree.getroot()
    server = item_at(root, ("ServerScriptService",))
    client = item_at(root, ("StarterPlayer", "StarterPlayerScripts"))
    install_script(server, "LavaGameManager", "Script", RELEASE / "LavaGameManager.server.luau")
    install_script(server, "RunnerCourse", "ModuleScript", RELEASE / "RunnerCourse.luau", create=True)
    modules = ensure_item(server, "RunnerV2", "Folder", create=True)
    for name in ("Config", "PatternDirector"):
        install_script(modules, name, "ModuleScript", SHARED / (name + ".luau"), create=True)
    for name in ("LavaHUD", "RunnerMovement"):
        install_script(client, name, "LocalScript", RELEASE / (name + ".client.luau"))
    refs = [item.get("referent") for item in root.iter("Item") if item.get("referent")]
    if len(refs) != len(set(refs)):
        raise ValueError("Die Ausgabe hätte doppelte Roblox-Referenzen.")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=output.parent, suffix=".tmp", delete=False) as temporary:
        temporary_path = Path(temporary.name)
    try:
        tree.write(temporary_path, encoding="utf-8")
        temporary_path.replace(output)
    finally:
        temporary_path.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Erzeugt eine lokale Lava-Runner-Spielkopie.")
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    try:
        build(args.source, args.output)
    except (OSError, ValueError, ET.ParseError) as error:
        parser.exit(1, f"{error}\n")
    print(args.output)
