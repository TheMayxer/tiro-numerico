package;

import flixel.FlxGame;
import openfl.display.Sprite;
import backend.*;
import states.*;

class Main extends Sprite
{
	public function new()
	{
		super();
		addChild(new FlxGame(0, 0, Init, 60, 60, true));
		addChild(new CoolFPSCounter(5,5));
	}
}
