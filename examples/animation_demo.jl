# from BUI/examples/animation_demo.py

using PyCall

function load_bui()
    try
        bui = pyimport("blenderui")
        return ("blenderui", bui)
    catch err # PyCall.PyError
    end
    BUIPY_BUILD_DIR = ENV["BUIPY_BUILD_DIR"]
    sys = pyimport("sys")
    pushfirst!(sys."path", normpath(BUIPY_BUILD_DIR, "../bindings/python"))
    return ("bui", pyimport("bui"))
end

(loaded_name, bui) = load_bui()

function import_bui(pkg)
    pyimport(pkg)
end

gsap = import_bui("bui.gsap")
motion = import_bui("bui.motion")
bui_components = import_bui("bui.components")
(; App, Button, Column, ColorSwatch, Label, NumberSlider, ProgressBar) = bui_components
@info App

eased = NumberSlider("Ease", 0, min=0, max=100)
sprung = NumberSlider("Spring", 0, min=0, max=100)
bar = ProgressBar(0.0)
swatch = ColorSwatch("Tint", (0.28, 0.45, 0.70, 1.0))
state = Dict("high" => false)

function play()
    @info :play
end

app = App("Animation",
          (360, 260),
          Column(Label("Press the button"), eased, sprung, bar, swatch, Button("Animate", play), padding=8, spacing=6))
motion.mount(eased, initial=Dict("value" => 0), animate=Dict("value" => 50), transition=Dict("duration" => 0.6))
app.run()
