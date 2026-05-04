package backend;

import openfl.display.Sprite;
import openfl.text.TextField;
import openfl.text.TextFormat;
class CoolFPSCounter extends Sprite
{
    //https://github.com/DoidoTeam/FNF-Doido-Engine/blob/pudim/source/doido/objects/system/FPSCounter.hx
    //https://github.com/openfl/openfl/blob/develop/src/openfl/display/FPS.hx
    var waterMark:TextField;
    var fpsField:TextField;
    var times:Array<Float>;
    var currentTime:Float;

    public function new(x:Float, y:Float) {
        super();

        this.x = x;
        this.y = y;

        var bg = new Sprite();
        bg.graphics.beginFill(0x000000, 0.5);
        bg.graphics.drawRoundRect(x, y, 215, 20*2+15,10,10);
        bg.graphics.endFill();
        addChild(bg);

        waterMark = createField(x+5,y,"Feito com HaxeFlixel!", 500);
        addChild(waterMark);

        fpsField = createField(x+5,y+25,"FPS: 1000", 500);
        addChild(fpsField);

        currentTime = 0;
        times = [];

    }

    private override function __enterFrame(elapsed:Float) {

        currentTime += elapsed;
        times.push(currentTime);

        while (times[0] < currentTime - 1000) {
            times.shift();
        }

        fpsField.text = "FPS: " + times.length;
    }

    function createField(x:Float, y:Float, ?size:Int = 20, text:String, width:Float = 0) {
        var txt = new TextField();
        txt.x = x;
        txt.y = y;
        txt.text = text;

        if(width!=0)
            txt.width = width;

        txt.selectable = false;
        txt.defaultTextFormat = new TextFormat(Paths.font('comic-neue'), size, 0xFFFFFF);

        return txt;
    }
}