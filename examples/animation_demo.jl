# from BUI/examples/animation_demo.py

using PyCall

function load_bui()
    name = "blenderui"
    try
        bui = pyimport(name)
        return (name, bui)
    catch err # PyCall.PyError
    end
    BUIPY_BUILD_DIR = ENV["BUIPY_BUILD_DIR"]
    sys = pyimport("sys")
    pushfirst!(sys."path", normpath(BUIPY_BUILD_DIR, "../bindings/python"))
    name = "bui"
    return (name, pyimport(name))
end

(loaded_name, bui) = load_bui()

function import_bui(pkg)
    pyimport(pkg)
end

gsap = import_bui("bui.gsap")
motion = import_bui("bui.motion")
bui_components = import_bui("bui.components")
(; App, Button, Column, ColorSwatch, Label, NumberSlider, ProgressBar) = bui_components

function build()
    eased = NumberSlider("Ease", 0, min=0, max=100)
    sprung = NumberSlider("Spring", 0, min=0, max=100)
    bar = ProgressBar(0.0)
    swatch = ColorSwatch("Tint", (0.28, 0.45, 0.70, 1.0))
    state = Dict("high" => false)

    function play()
        state["high"] = !(state["high"])
        to = ifelse(state["high"], 90, 10)
        gsap.to(eased, value=to, duration=0.8, ease="power2.out")
        motion.animate(sprung, Dict("value" => to), type="spring", stiffness=120, damping=8)
        tl = gsap.timeline(defaults=Dict("duration" => 0.5))
        tl.to(bar, factor=1.0, ease="power1.inOut").to(bar, factor=0.2, ease="power1.inOut")
        gsap.to(swatch, color=ifelse(state["high"], (0.91, 0.56, 0.24, 1.0), (0.28, 0.45, 0.70, 1.0)), duration=0.6)
    end

    app = App("Animation",
              (360, 260),
              Column(Label("Press the button"), eased, sprung, bar, swatch, Button("Animate", play), padding=8, spacing=6))
    motion.mount(eased, initial=Dict("value" => 0), animate=Dict("value" => 50), transition=Dict("duration" => 0.6))
    return app
end

if Base.Filesystem.samefile(PROGRAM_FILE, @__FILE__)
    app = build()
    app.run()
end
