# from BUI/examples/components_demo.py

using TestBUI # bui_import
using PyCall # @pydef
using Printf # @sprintf

components = bui_import("bui.components")

(; App, Box, Button, Checkbox, ColorRamp, ColorSwatch, Column,  # noqa: E402
   CurveMapping, Decorator, Dropdown, EnumRow, Grid, GridView,
   Histogram, HotkeyField, IconButton, IDSelector, Label, ListView,
   MenuBar, MenuItem, NormalBall, NumberField, NumberSlider, Panel,
   PathField, PieMenu, Popover, ProgressBar, Row, ScrollView,
   SearchField, Separator, SideTabs, Split, Tabs, TextField, Toggle,
   TreeItem, TreeView, VectorField, Area, MenuButton, Node,
   NodeEditor, Spacer) = components

"""A properties-editor page: padded column of panels."""
function page(children...)
    return Column(children..., padding=8, spacing=2)  # UI_PANEL_MARGIN_X / _Y: 0.4 / 0.1 units
end

"""Blender property row: right-aligned label | value | keyframe dot."""
function prop(label, component; decorate=true)
    right = ifelse(decorate, Row(component, Decorator(weight=0)), component)
    return Split(Label(label, align="right"), right, factor=0.4)
end

# Pages
function object_page(status, progress)
    transform = Panel(
        "Transform",
        VectorField("Location", (0.0, 1.25, 0.0), suffix=" m",
                    description="Location of the object\nAlt+drag edits X, Y and Z together"),
        VectorField("Rotation", (0.0, 0.0, 90.0), suffix="°", step=5,
                    description="Rotation in degrees"),
        prop("Scale", NumberSlider("", 1.0, min=0.0, max=4.0, step=0.1,
                                   description="Uniform scale",
                                   on_change=v -> progress.set_value(v / 4))),
        prop("Mode", Dropdown(items=["Object Mode", "Edit Mode", "Sculpt Mode",
                                     "Vertex Paint", "Weight Paint", "Texture Paint"],
                              icons=["OBJECT_DATAMODE", "EDITMODE_HLT", "SCULPTMODE_HLT",
                                     "BRUSH_DATA", "BRUSH_DATA", "TEXTURE"],
                              description="Interaction mode")),
        icon="OBJECT_DATA",
    )
    visibility = Panel(
        "Visibility",
        Row(Toggle("", true, icon="RESTRICT_SELECT_OFF", description="Selectable"),
            Toggle("", true, icon="HIDE_OFF", description="Show in viewports"),
            Toggle("", true, icon="RESTRICT_RENDER_OFF", description="Show in renders"),
            align=true),
        Grid(Checkbox("Camera", true), Checkbox("Diffuse", true), Checkbox("Glossy", true),
             Checkbox("Transmission", true), Checkbox("Volume Scatter", false),
             Checkbox("Shadow", true), columns=2),
        Panel("Mask", Checkbox("Shadow Catcher"), Checkbox("Holdout")),
        Panel("Motion Blur", prop("Steps", NumberField("", 1, min=1, max=7)),
              header=[Checkbox("", true)]),
    )
    viewport = Panel(
        "Viewport Display",
        prop("Display As", EnumRow(items=["Bounds", "Wire", "Solid", "Textured"],
                                   icons=["MESH_CUBE", "SHADING_RENDERED", "MATERIAL",
                                          "TEXTURE"], icon_only=true, value="Textured")),
        prop("Color", ColorSwatch(value=(0.28, 0.45, 0.70, 1.0),
                                  description="Viewport display color")),
        prop("Shading", EnumRow(items=["Flat", "Smooth", "Auto"], value="Smooth")),
        Row(Toggle("X"), Toggle("Y", true), Toggle("Z"), align=true),
        collapsed=true,
    )
    return page(
        IDSelector(["Cube", "Camera", "Light", "Suzanne"], "Cube", icon="OBJECT_DATA"),
        transform, visibility, viewport,
    )
end

function modifiers_page()
    ramp = ColorRamp(((0.0, (0.05, 0.05, 0.2, 1.0)), (0.45, (0.9, 0.3, 0.1, 1.0)),
                      (1.0, (1.0, 0.95, 0.6, 1.0))), interpolation="Ease")
    curves = CurveMapping(((0.0, 0.0), (0.3, 0.18), (0.7, 0.85), (1.0, 1.0)),
                          channels=("C", "R", "G", "B"))
    subdiv = Panel(
        "Subdivision",
        EnumRow(items=["Catmull-Clark", "Simple"]),
        prop("Levels Viewport", NumberField("", 1, min=0, max=6)),
        prop("Render", NumberField("", 2, min=0, max=6)),
        Checkbox("Optimal Display", true),
        icon="MODIFIER",
    )
    return page(
        Row(Button("Add Modifier", icon="ADD"),
            IconButton("PREFERENCES", description="Modifier options", weight=0)),
        subdiv,
        Panel("Color Ramp", ramp, icon="TEXTURE"),
        Panel("RGB Curves", curves, icon="CURVE_DATA"),
    )
end

function material_page()
    bins = []
    for i in 1:48
        t = i / 47
        push!(bins, ((0.25 + 0.7 * t * (1 - t) * 4 * abs(sin(t * 7)) * 0.5,
                      0.2 + 0.6 * (1 - abs(t - 0.45) * 2) ^ 2,
                      0.15 + 0.5 * t ^ 2)))
    end
    tiles = GridView([("Metal", (0.7, 0.72, 0.75, 1)), ("Gold", (0.95, 0.75, 0.3, 1)),
                      ("Glass", (0.6, 0.85, 0.95, 1)), ("Rubber", (0.15, 0.15, 0.15, 1)),
                      ("Emission", (1.0, 0.5, 0.2, 1)), ("Wood", (0.5, 0.3, 0.15, 1)),
                      ("World", "WORLD"), ("Node", "NODE")], tile=3.6, rows=2)
    surface = Panel(
        "Surface",
        prop("Base Color", ColorSwatch(value=(0.8, 0.2, 0.15, 1.0))),
        prop("Emission", ColorSwatch(value=(1.0, 0.6, 0.2, 0.5), picker="square",
                                     description="Square picker (SV + Hue)")),
        prop("Metallic", NumberSlider("", 0.0, min=0, max=1, step=0.05)),
        prop("Roughness", NumberSlider("", 0.5, min=0, max=1, step=0.05)),
        prop("IOR", NumberField("", 1.45, min=1.0, max=4.0, step=0.01)),
        icon="MATERIAL",
    )
    return page(
        IDSelector(["Material", "Metal", "Glass"], "Material", icon="MATERIAL"),
        Panel("Preview", tiles),
        surface,
        Panel("Normal", Row(NormalBall("", (0.3, 0.5, 0.8)),
                            Column(Label("Drag the ball to aim"), Label("the light direction."),
                                   weight=2))),
        Panel("Histogram", Histogram(bins)),
    )
end

function setattr(o::PyObject, key, value)
    setindex!(o, value, key)
end

function outliner_page(status)
    scene = TreeItem("Scene Collection", icon="SCENE_DATA")
    props = TreeItem("Props", icon="OUTLINER_COLLECTION",
                     toggles=Dict("hide" => false, "render" => false))
    for (name, icon) in (("Cube", "MESH_CUBE"),
                         ("Suzanne", "MESH_CUBE"),
                         ("Plane", "MESH_CUBE"))
        props.add(TreeItem(name, TreeItem(string(name, " Mesh"), icon="MESH_DATA"),
                           TreeItem("Material", icon="MATERIAL"), icon="OBJECT_DATA",
                           expanded=false))
    end
    scene.add(TreeItem("Camera", icon="CAMERA_DATA"), TreeItem("Light", icon="LIGHT"), props)
    tree = TreeView([scene], rows=9, columns=("hide", "select", "render"),
                    on_change=it -> status.show("Selected " * ifelse(nothing === it, "", it.label)))

    names = ["Cube", "Camera", "Light", "Suzanne", "Plane", "Cylinder", "Empty", "Torus"]
    lst = ListView(names, rows=5, icons=repeat(["OBJECT_DATA"], length(names)))

    function filt_walk(item, text; roots=[])
        if occursin(lowercase(text), lowercase(item.label))
            push!(roots, item)
        end
        for c in item.children
            filt_walk(c, text; roots)
        end
        return roots
    end

    function filt(text)
        roots = filt_walk(scene, text)
        @info :filt roots
        tree.roots = [scene]
    end

    return page(
        SearchField(on_change=filt, description="Filter the tree"),
        tree,
        Panel("UI List", lst, Row(
            IconButton("ADD", () -> setattr(lst, "items", vcat(lst.items,
                @sprintf("Object.%03d", length(lst.items)))), emboss=true, weight=0),
            IconButton("REMOVE", () -> setattr(lst, "items", lst.items[1:end-1]),
                       emboss=true, weight=0))),
    )
end

function prefs_page(status)
    many = ScrollView(Column([Checkbox(@sprintf("Add-on %02d", i), i % 3 == 0) for i in 1:24]...),
                      rows=5)
    return page(
        Panel("Input",
              prop("Search", HotkeyField("", "F3"), decorate=false),
              prop("Render", HotkeyField("", "F12"), decorate=false),
              prop("Emulate", EnumRow(items=["Off", "3 Button", "Numpad"], vertical=true),
                   decorate=false),
              icon="PREFERENCES"),
        Panel("File Paths",
              prop("Fonts", PathField("", "//fonts/", directory=true), decorate=false),
              prop("Textures", PathField("", "//textures/", directory=true), decorate=false),
              prop("Temp", TextField(placeholder="Temporary directory"), decorate=false)),
        Panel("Add-ons", SearchField(), many),
        Panel("Interface",
              Popover("Viewport Options",
                      Checkbox("Show Gizmos", true), Checkbox("Show Overlays", true),
                      NumberSlider("Opacity", 0.8), icon="PREFERENCES"),
              Tabs([("Resolution", Box(prop("Scale", NumberSlider("", 1.0, min=0.5, max=2),
                                            decorate=false))),
                    ("Text", Box(prop("Hinting", Dropdown(items=["Auto", "None", "Slight",
                                                                 "Full"]), decorate=false)))]),
              Row(Button("Save Preferences", icon="FILE",
                         on_click=() -> status.show("Preferences saved")),
                  Button("Disabled", enabled=false))),
    )
end

# Window
@pydef mutable struct Status <: Label
    function show(self, text)
        self.text = text
    end
end

function nodes_page(status)
    """A Geometry Node Editor area: drag sockets to link, Ctrl+RMB to cut, MMB to pan."""
    grp_in = Node("Group Input", outputs=[("Geometry", "geometry")], location=(-420, 0),
                  kind="group")
    noise = Node("Noise Texture", inputs=[("Scale", "float", 5.0), ("Detail", "float", 2.0),
                                          ("Roughness", "float", 0.5)],
                 outputs=[("Fac", "float"), ("Color", "color")], location=(-420, 120),
                 kind="texture")
    setpos = Node("Set Position", inputs=[("Geometry", "geometry"), ("Offset", "vector")],
                  outputs=[("Geometry", "geometry")], location=(-120, 0), kind="geometry")
    combine = Node("Combine XYZ", inputs=[("X", "float", 0.0), ("Y", "float", 0.0),
                                          ("Z", "float", 0.0)],
                   outputs=[("Vector", "vector")], location=(-250, 180), kind="converter")
    grp_out = Node("Group Output", inputs=[("Geometry", "geometry")], location=(140, 0),
                   kind="group")
    ed = NodeEditor([grp_in, noise, combine, setpos, grp_out],
                    links=[(grp_in, 0, setpos, 0), (noise, 0, combine, 2),
                           (combine, 0, setpos, 1), (setpos, 0, grp_out, 0)],
                    on_links=links -> status.set("text", @sprintf("%d links", length(links))))
    return Area("Geometry Node Editor", ed,
                header=[MenuButton("View", ["Frame All"]), MenuButton("Select", ["All"]),
                        MenuButton("Add", ["Math", "Mix"]), Spacer()],
                on_editor=name -> status.set("text", "Editor: " + name))
end

function build()
    status = Status("Q: pie menu · right-click values · drag panel grips", align="left",
                    icon="INFO")
    progress = ProgressBar(0.25, "Rendering 25%")

    function say(text)
        return () -> status.show(text)
    end

    recent = [MenuItem(@sprintf("/projects/%s.blend", n), say(string("Open ", n))) for n in
              ("robot", "forest", "studio")]
    menubar = MenuBar(
        ("File", [MenuItem("New", say("New file"), icon="FILE", shortcut="Ctrl N"),
                  MenuItem("Open...", say("Open"), icon="FILE_FOLDER", shortcut="Ctrl O"),
                  MenuItem("Open Recent", submenu=recent, shortcut="Shift Ctrl O"),
                  "-",
                  MenuItem("Save", say("Saved"), icon="FILE", shortcut="Ctrl S"),
                  MenuItem("Save As...", say("Save as"), shortcut="Shift Ctrl S"),
                  MenuItem("Auto Save", checked=true),
                  "-",
                  MenuItem("Import", submenu=[MenuItem("glTF 2.0"), MenuItem("FBX"),
                                              MenuItem("Wavefront (.obj)")], icon="IMPORT"),
                  MenuItem("Export", submenu=[MenuItem("glTF 2.0"), MenuItem("USD")],
                           icon="EXPORT"),
                  "-",
                  MenuItem("Quit", say("Quit"), shortcut="Ctrl Q")]),
        ("Edit", [MenuItem("Undo", say("Undo"), icon="LOOP_BACK", shortcut="Ctrl Z"),
                  MenuItem("Redo", say("Redo"), icon="LOOP_FORWARDS", shortcut="Shift Ctrl Z"),
                  "-",
                  MenuItem("Lock Object Modes", checked=false),
                  MenuItem("Preferences...", say("Preferences"), icon="PREFERENCES")]),
        ("Render", [MenuItem("Render Image", say("Render"), icon="RENDER_STILL",
                             shortcut="F12"),
                    MenuItem("Render Animation", say("Animation"), shortcut="Ctrl F12"),
                    MenuItem("View Render", enabled=false, shortcut="F11")]),
        ("Help", [MenuItem("Manual", icon="INFO"), MenuItem("Report a Bug", icon="ERROR")]),
        right=[IconButton("PLAY", say("Play"), description="Play animation"),
               IconButton("SEARCH", say("Search"), description="Search (F3)")],
    )

    pages = SideTabs([
        ("OBJECT_DATA", "Object", object_page(status, progress)),
        ("MODIFIER", "Modifiers", modifiers_page()),
        ("MATERIAL", "Material", material_page()),
        ("OUTLINER", "Outliner", outliner_page(status)),
        ("PREFERENCES", "Preferences", prefs_page(status)),
        ("GEOMETRY_NODES", "Nodes", nodes_page(status)),
    ])

    app = App("BUI — Blender components", (520, 900), pages,
              Column(progress, status, padding=8, spacing=4),
              header=menubar, padding=0, spacing=0)

    function pie()
        PieMenu.show(app.ctx, [
            MenuItem("Object Mode", say("Object Mode"), icon="OBJECT_DATAMODE"),
            MenuItem("Edit Mode", say("Edit Mode"), icon="EDITMODE_HLT"),
            MenuItem("Sculpt Mode", say("Sculpt Mode"), icon="SCULPTMODE_HLT"),
            MenuItem("Vertex Paint", say("Vertex Paint"), icon="BRUSH_DATA"),
            MenuItem("Weight Paint", say("Weight Paint"), icon="BRUSH_DATA"),
            MenuItem("Texture Paint", say("Texture Paint"), icon="TEXTURE"),
        ], "Mode")
    end

    app.bind("q", pie)
    app.bind("ctrl+s", say("Saved"))
    return app
end

if Base.Filesystem.samefile(PROGRAM_FILE, @__FILE__)
    build().run()
end
