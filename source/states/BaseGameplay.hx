package states;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.input.keyboard.FlxKey;
import flixel.input.keyboard.FlxKeyboard;
import flixel.math.FlxMath;
import flixel.math.FlxVelocity;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import haxe.Json;
import sys.io.File;
import flixel.util.FlxColor;
import flixel.tile.FlxTilemap;
import flixel.tile.FlxBaseTilemap;
import flixel.util.FlxStringUtil;
import characters.*;
import backend.*;
import substates.*;
import flixel.math.FlxPoint;

class BaseGameplay extends FlxState
{

    public static var player:Player;
    public static var camFollow:FlxObject;
    public static var gun:FlxSprite;

    public static var camGame:FlxCamera;
	public static var camHUD:FlxCamera;

    public static var balasGroup:FlxSpriteGroup;
    public static var enemyGroup:FlxTypedGroup<Enemy>;
    public static var conjGroup:FlxSpriteGroup;

    public var PlayerCollisor = null;
    public var PlayerChar = null;

    var curConj:Int = 0;
    var lastConj:Int;

    public var isDirector:Bool = false;

    public static var conjuntos:Array<String> = [
		'irracional',
		'natural',
		'racional',
		'inteiro'
	];

    var ChangeConjKeys:Array<FlxKey> = [
        FlxKey.ONE,
        FlxKey.TWO,
        FlxKey.THREE,
        FlxKey.FOUR
    ];

    override function create() {

        isDirector = MapManager.curMap == 'diretor';

        camGame = new FlxCamera();
		FlxG.cameras.reset(camGame);
		FlxG.cameras.setDefaultDrawTarget(camGame, true);

		camHUD = new FlxCamera();
		camHUD.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(camHUD, false);

		camGame.zoom = 1.5;
		FlxTween.tween(camGame, {zoom: 1},1,{ease:FlxEase.expoOut});
		camHUD.fade(FlxColor.BLACK, 1, true);

        player = new Player(0,0);
        add(player);
        PlayerCollisor = player.collisor;
        PlayerChar = player.char;

        camFollow = new FlxObject(0,0,1,1);
        add(camFollow);

        camGame.follow(camFollow, NO_DEAD_ZONE, 0.08);

        super.create();

        initPlayerPos(10,10);

        initGun();

    }

    public var playerPos:FlxPoint = new FlxPoint(0,0);
    public var CameraFollowPlayer:Bool = true;
    public var LookAtMouse:Bool = true;
    public var CanChangeGun:Bool = true;

    override function update(elapsed:Float) {
        super.update(elapsed);

        playerPos = FlxPoint.get(PlayerChar.getPosition().x, PlayerChar.getPosition().y);

        if(CameraFollowPlayer)
            camFollow.setPosition(playerPos.x  + PlayerChar.width/2 + (FlxG.mouse.deltaViewX*0.8), playerPos.y + PlayerChar.height/2 + (FlxG.mouse.deltaViewY*0.8));

        setupGunProperties();
        //createBulletWhenShoot();


    }

    public function initPlayerPos(x:Float, y:Float) {
        PlayerCollisor.setPosition(Math.floor(x), Math.floor(y));
        camFollow.setPosition(x + PlayerChar.width/2 ,y + PlayerChar.height/2);
    }

    function setupGunProperties() {
		if(gun == null) return;

        for(key in ChangeConjKeys) {
            if(CanChangeGun&&FlxG.keys.anyJustPressed([key])) curConj = ChangeConjKeys.indexOf(key);
        }

		if(lastConj!=curConj) {
			gun.loadGraphic(Paths.image('armas maneiras/'+conjuntos[curConj]));
			gun.updateHitbox();
			lastConj = curConj;
		}

		if(LookAtMouse) gun.angle = Math.atan2(FlxG.mouse.y - gun.y, FlxG.mouse.x - gun.x)*180/Math.PI;
		gun.setPosition(playerPos.x,(PlayerChar.y + PlayerChar.height/2 - gun.height/2) + 20);
		gun.flipY = gun.angle >= 90.0 || gun.angle <= -90;
        gun.updateHitbox();
	}

    function createBulletWhenShoot() {
		if(gun == null) return;
		
		if(FlxG.mouse.justPressed) {
			FlxG.sound.play(Paths.sound('tiro'), 0.2, false);

			var sigmasBasics = new FlxSprite(player.x + player.width/2, player.y + player.height/2 - 15,Paths.image('balinha'));
			sigmasBasics.velocity.y = -500;
			sigmasBasics.acceleration.y = 1700;
			sigmasBasics.velocity.x = FlxG.random.float(-90,90);
			sigmasBasics.angularVelocity = FlxG.random.float(-200,200);
			add(sigmasBasics);
			FlxTween.tween(sigmasBasics, {alpha: 0}, 1, {onComplete: (_)-> sigmasBasics.destroy()});

			var bl = new FlxSprite(player.x + player.width/2, player.y + player.height/2 - 25);
			bl.velocity.add(FlxVelocity.velocityFromAngle(gun.angle, 4900));
			balasGroup.add(bl);
		}
	}

    public function initGun() {
        if(gun == null) {
            gun = new FlxSprite(playerPos.x, playerPos.y, Paths.image('armas maneiras/'+PlayState.conjuntos[curConj]));
            gun.setPosition(playerPos.x ,playerPos.y + PlayerCollisor.height/2 - gun.height/2);
            insert(members.indexOf(player)+1, gun);
        }
    }

}