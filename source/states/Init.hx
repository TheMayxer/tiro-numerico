package states;

import flixel.FlxG;
import flixel.FlxState;

class Init extends FlxState
{
    override function create() {
        super.create();

        FlxG.switchState(()-> new Voz(0, MainMenu.new)); //😼/*()-> new Voz(0, MainMenu.new)*/

    }
}