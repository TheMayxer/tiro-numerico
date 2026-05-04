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
import flixel.graphics.frames.FlxAtlasFrames;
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
import flixel.path.FlxPath;
import flixel.math.FlxPoint;
import substates.*;

class PlayState extends FlxState
{
	public static var player:Player;
	public static var arma:FlxSprite;
	public static var camFollow:FlxObject;
	public static var healthBar:FlxBar;
	public static var bossBarrinha:FlxBar;
	public static var mapBg:FlxSprite;

	public static var camGame:FlxCamera;
	public static var camHUD:FlxCamera;

	//public static var alreadyTalked:Bool = false;

	public static var curConj:Int = 0;
	public static var lastConj:Int;
	public static var whichConj:String = '';
	public static var bossHealth:Float = 100;
	public static var isDirector:Bool = false;
	public static var died:Bool = false;
	public static var bossTalked:Bool = false;
	public static var battleStarted:Bool = false;

	public static var optionsGroup:FlxSpriteGroup;
	public static var balasGroup:FlxSpriteGroup;
	public static var enemyGroup:FlxTypedGroup<OtherEnemy>;
	public static var collisionGroup:FlxSpriteGroup;
	public static var tileMap:FlxTilemap;
	public static var diretorBoss:Boss;
	public static var comeBack:FlxSprite;
	public static var airPlane:FlxSprite;
	public static var npc:NPC;

	public static var conjuntos:Array<String> = [
		'irracional',
		'natural',
		'racional',
		'inteiro'
	];

	var bossAttacks = [
		'boliche',
		'pergunta'
	];

	var ChangeConjKeys:Array<FlxKey> = [
        FlxKey.ONE,
        FlxKey.TWO,
        FlxKey.THREE,
        FlxKey.FOUR
    ];

	public static var curBossAttack:Int = 0;
	var lastcurBossAttack:Int  = 1;

	override public function create()
	{

		if(died) {
			died = false;
			player.health = 100;
		}

		isDirector = MapManager.curMap == 'diretor';

		FlxG.worldBounds.set(0,0,5000,5000);

		//if(FlxG.sound.music == null) FlxG.sound.playMusic('assets/music/mainMusic.ogg', 0.7, true);

		if (FlxG.sound.music == null || !FlxG.sound.music.playing) {
			FlxG.sound.playMusic(Paths.music('mainMusic'), 0.0, true);
			FlxG.sound.music.fadeIn(5, 0.0, 0.5);	
		}

		if(isDirector) {
			FlxG.sound.music.stop();
			FlxG.sound.playMusic(Paths.music('ultrakill'), 0.0, true);
			FlxG.sound.music.fadeIn(5, 0.0, 0.5);
		}

		MapManager.loadMap(MapManager.curMap);

		camGame = new FlxCamera();
		FlxG.cameras.reset(camGame);
		FlxG.cameras.setDefaultDrawTarget(camGame, true);

		camHUD = new FlxCamera();
		camHUD.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(camHUD, false);

		camGame.zoom = 1.5;
		FlxTween.tween(camGame, {zoom: 1},1,{ease:FlxEase.expoOut});
		camHUD.fade(FlxColor.BLACK, 1, true);

		var backg = new FlxSprite(0,0,Paths.image('fundo'));
		backg.scrollFactor.set();
		add(backg);

		mapBg = new FlxSprite(0,0,Paths.image('maps/'+MapManager.curMap+'/texture'));
		add(mapBg);

		tileMap = setupTileMap();
		add(tileMap);

		if(!isDirector) {
			comeBack = new FlxSprite(MapManager.exitBlockPos[0], MapManager.exitBlockPos[1]);
			switch(MapManager.curMap) {
				case 'quadra' :
					comeBack.makeGraphic(65, 256, FlxColor.BLACK);
				case 'entrada' :
					comeBack.makeGraphic(65, 115, FlxColor.BLACK);
				case 'patio' :
					comeBack.makeGraphic(79, 325, FlxColor.BLACK);
			}
			add(comeBack);
		}
		

		player = new Player(MapManager.playerPos[0],MapManager.playerPos[1]);
		add(player);

		arma = new FlxSprite(player.x, player.y + player.height/2, Paths.image('armas maneiras/'+conjuntos[curConj]));
		add(arma);

		if(MapManager.curMap == 'patio') {

		 	var dead = new FlxSprite(834.35, 400, Paths.image('maps/patio/dead'));
		 	add(dead);

		 	var trees = new FlxSprite(354, 1322, Paths.image('maps/patio/trees'));
		 	//trees.scrollFactor.set(0.5, 0.5);
		 	add(trees);
		}

		if(!isDirector) {
		 	switch(MapManager.curMap) {
		 		case "entrada" : npc = new NPC(1192, 621, 'pico', 1 ,player, this);
		 		case "quadra" : npc = new NPC(2271, 112, 'oi', 2 ,player, this);
		 		case "patio" : npc = new NPC(2771, 239, 'bola', 3 ,player, this);
		 	}
		 	add(npc);
		}

		camFollow = new FlxObject(player.x, player.y, 1, 1);
		add(camFollow);

		camGame.follow(camFollow, NO_DEAD_ZONE, 0.08);

		balasGroup = new FlxSpriteGroup();
		add(balasGroup);

		enemyGroup = new FlxTypedGroup<OtherEnemy>();
		add(enemyGroup);

		if(MapManager.enemyPositions.length > 0) {
			for(i in 0...MapManager.enemyPositions.length) {
				var enemy:OtherEnemy = new OtherEnemy(MapManager.enemyPositions[i][0],MapManager.enemyPositions[i][1]);
				enemyGroup.add(enemy);
			}
		}

		if(isDirector) {
			diretorBoss = new Boss(690,150);
			add(diretorBoss);
			diretorBoss.health = 100;
		}
		
		var icon = new FlxSprite(10,0,Paths.image('playerIcon'));
		icon.y = (FlxG.height - icon.height) - 10;
		add(icon);
		icon.cameras = [camHUD];

		healthBar = new FlxBar(icon.x + icon.width + 10,icon.y + icon.height - 50,LEFT_TO_RIGHT, 300,20, player, "health",0,100, true);
		healthBar.createFilledBar(FlxColor.RED, FlxColor.GREEN, true, FlxColor.BLACK, 2);
		add(healthBar);
		healthBar.cameras = [camHUD];

		optionsGroup = new FlxSpriteGroup();
		optionsGroup.cameras = [camHUD];
		add(optionsGroup);

		for (i in 0...conjuntos.length) {
			var op = new FlxSprite(0,120+(120*i), Paths.image('conjuntos/'+conjuntos[i]));
			op.x = FlxG.width - op.width - 10;
			op.ID = i;
			op.alpha = 0.85;
			optionsGroup.add(op);
		}

		if(isDirector) {
			bossBarrinha = new FlxBar(diretorBoss.x - 20 ,diretorBoss.y - 30 ,LEFT_TO_RIGHT, 300,20, diretorBoss, "health",0,100, true);
			bossBarrinha.createFilledBar(FlxColor.RED, FlxColor.GREEN, true, FlxColor.BLACK, 2);
			add(bossBarrinha);
			bossBarrinha.cameras = [camHUD];
			if(bossTalked) diretorBoss.animation.play('rindo');

			airPlane = new FlxSprite();
			airPlane.frames = FlxAtlasFrames.fromSparrow(Paths.image('plane'), 'assets/images/plane.xml');
			airPlane.animation.addByPrefix('crash', 'crash0', 24, false);
			airPlane.animation.onFinish.add(function(animName:String) {
				//FlxG.switchState(End.new);
				setupFinal();
			});
			airPlane.cameras = [camHUD];
			airPlane.visible = false;
			add(airPlane);

			if(!bossTalked) {
				openSubState(new DialogueSubState(4, function(){
            		diretorBoss.animation.play('rindo');
				}));
				bossTalked = true;
			}
		}

		

		super.create();
	}

	public static var bossAtackTimer:Float = 0;
	public static var attackFinished:Bool = false;
	var canShoot:Bool = true;

	var noShirts:Float = 0;

	var finalTimer:Float = 0;
	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		setupCollisions();

		changeGun();
		setupGunProperties();
		
		optionsGroup.forEachExists(function (spr:FlxSprite) {
			spr.scale.set(
				FlxMath.lerp(spr.scale.x, curConj == spr.ID ? 1.2:1, elapsed*8),
				FlxMath.lerp(spr.scale.y, curConj == spr.ID ? 1.2:1, elapsed*8)
			);
		});

		createBulletWhenShoot();
		checkBulletsAndEnemiesCollision();
		
		checkIfPlayerHealthIsLow();

		setCameraPositions();

		exitPlayState();

		checkAndChangeMap();

		setupBossFight(elapsed);
		setupEnemiesProperties();

		if(finalTimer > 0) {
			finalTimer -= elapsed;

			if(finalTimer <= 0) {
				finalTimer = 0;
				FlxG.switchState(()-> new Cutscene(1));
			}
		}
		
	}

	override function draw() {

		if(diretorBoss!=null) 
			diretorBoss.draw();

		super.draw();

	}

	function checkIfPlayerHealthIsLow() {
		if(player.health <= 0) {
			died = true;
			openSubState(new DeathScreen(function(){
				MapManager.loadMap('entrada');
            	MapManager.curMapIndex = 0;
				FlxG.resetState();

				FlxTween.tween(FlxG.sound.music, {pitch: 1}, 1);
				FlxTween.tween(FlxG.sound.music, {volume: 1}, 1);
			}));
		} 
	}

	function exitPlayState() {
		if(FlxG.keys.justPressed.ESCAPE) openSubState(new VoltarSubState(this, new MainMenu(), function() {
			for(bool in [player.canWalk, bossTalked, battleStarted]) bool = false;
			player.canWalk = false;
			canShoot = false;

			enemyGroup.forEachExists((enemy:OtherEnemy)-> enemy.shouldFollowPlayer = false);
		}));
	}

	function setupBossFight(e:Float) {
		if(isDirector && battleStarted) {
			if(lastcurBossAttack!=curBossAttack) {
				lastcurBossAttack = curBossAttack;

				switch(bossAttacks[curBossAttack]) {
					case 'boliche':
						for(i in 0...4) {
							var enemy = new OtherEnemy(diretorBoss.x + 50, diretorBoss.y + 150);
							enemyGroup.add(enemy);
							enemy.collisor.velocity.set(FlxG.random.float(-400,-200), FlxG.random.float(-200,200));
							enemy.collisor.scale.set(0,0);
							FlxTween.tween(enemy.collisor, {"scale.x":1, "scale.y":1}, 0.5, {ease:FlxEase.quartOut});
							enemy.collisor.elasticity = 1;
						}
					case 'pergunta':
						openSubState(new PerguntaSubState());
				}
			}

			if(bossAttacks[curBossAttack] == 'boliche' && enemyGroup.length == 0 && !attackFinished) {
				bossAtackTimer = 1;
				attackFinished = true;
				diretorBoss.animation.play('irritado');
			}

			if(diretorBoss.health > 0) {

				if(bossAtackTimer > 0) {
					bossAtackTimer -= e;

					if(bossAtackTimer <= 0) {
						bossAtackTimer = 0;
						attackFinished = false;
						curBossAttack ++;
						curBossAttack = FlxMath.wrap(curBossAttack, 0, bossAttacks.length-1);
					}
				} 
			} else {
				if(!airPlane.visible) {
					FlxG.sound.music.fadeOut(0.5, 0);
					FlxG.sound.play(Paths.sound('death'), 0.5, false);
					noShirts = 1.5;
					airPlane.visible = true;
					airPlane.animation.play('crash');
					enemyGroup.forEachExists((enemy:OtherEnemy)-> enemy.destroy());
				}
			}

			if(noShirts > 0) {
				noShirts -= e;

				if(noShirts <= 0) {
					diretorBoss.animation.play('morrendo');
					noShirts = 0;
				}
			}
			
		}

	}

	function setupEnemiesProperties() {
		enemyGroup.forEachExists(function(en:OtherEnemy) {
			if(!isDirector) en.followPlayer(player, tileMap);

			en.damagePlayer(player);
		});
	}

	function setupCollisions() {
		FlxG.collide(player.collisor, tileMap);
		

		enemyGroup.forEachExists(function(enemy:OtherEnemy){
			FlxG.collide(enemy.collisor, tileMap);
			if(!isDirector) FlxG.collide(enemy.collisor, enemy.collisor);
		});
		
	}

	function setupGunProperties() {
		if(arma == null) return;

		if(lastConj!=curConj) {
			arma.loadGraphic(Paths.image('armas maneiras/'+conjuntos[curConj]));
			arma.updateHitbox();
			lastConj = curConj;
		}

		
		arma.angle = Math.atan2(FlxG.mouse.y - arma.y, FlxG.mouse.x - arma.x)*180/Math.PI;
		arma.setPosition(player.char.x,player.char.y + player.char.height/2 - arma.height/2+20);
		arma.flipY = arma.angle >= 90.0 || arma.angle <= -90;
	}

	function changeGun() {
		if(arma == null) return;

		for(key in ChangeConjKeys){
			if(FlxG.keys.anyJustPressed([key])) curConj = ChangeConjKeys.indexOf(key);
		}
	}

	function createBulletWhenShoot() {
		if(arma == null || !canShoot) return;
		
		if(FlxG.mouse.justPressed) {
			FlxG.sound.play(Paths.sound('tiro'), 0.2, false);

			var sigmasBasics = new FlxSprite(player.char.x + player.char.width/2, player.char.y + player.char.height/2,Paths.image('balinha'));
			sigmasBasics.velocity.y = -500;
			sigmasBasics.acceleration.y = 1700;
			sigmasBasics.velocity.x = FlxG.random.float(-90,90);
			sigmasBasics.angularVelocity = FlxG.random.float(-200,200);
			add(sigmasBasics);
			FlxTween.tween(sigmasBasics, {alpha: 0}, 1, {onComplete: (_)-> sigmasBasics.destroy()});

			var bl = new FlxSprite(player.char.x + player.char.width/2, player.char.y + player.char.height/2, Paths.image('balinha'));
			bl.setPosition(player.char.x + player.char.width/2, player.char.y + player.char.height/2 - bl.height/2);
			bl.velocity.add(FlxVelocity.velocityFromAngle(arma.angle, 4900));
			bl.angle = arma.angle;
			balasGroup.add(bl);
		}
	}

	function checkBulletsAndEnemiesCollision() {
		balasGroup.forEachExists(function(spr:FlxSprite) {
			enemyGroup.forEachExists(function(en:OtherEnemy) {

				if(spr.overlaps(en.char)) {
					if(conjuntos[curConj] == en.actualConj){
						enemyGroup.remove(en, true);
						en.destroy();
					} 
					spr.destroy();
				}
			});
		});
	}

	function setCameraPositions() {
		var camFollowPos = {
			x: isDirector ? mapBg.x + mapBg.width/2 : player.char.x  + player.char.width/2 + FlxG.mouse.deltaViewX*0.8,
			y: isDirector ? mapBg.y + mapBg.height/2 : player.char.y + player.char.height/2 + FlxG.mouse.deltaViewY*0.8
		};

		camFollow.setPosition(camFollowPos.x, camFollowPos.y);
	}

	function checkAndChangeMap() {
		if(!isDirector && enemyGroup.length == 0 && player.collisor.overlaps(comeBack)) {
			player.canWalk = false;
			camHUD.fade(FlxColor.BLACK, 1.1, false, function(){
				MapManager.changeMap();
				FlxG.resetState();
			});

        	FlxTween.tween(camGame, {zoom: 1.5}, 1.2, {ease:FlxEase.expoIn});
		}
	}

	function setupTileMap() {
		var tileTT = new FlxTilemap();
		tileTT.loadMapFromCSV(
			FlxStringUtil.imageToCSV(Paths.image('maps/'+MapManager.curMap+'/tileMap')),
			Paths.image('maps/'+MapManager.curMap+'/tile'),
			MapManager.tile_Size,
			MapManager.tile_Size,
			OFF,
			0,
			1
		);
		tileTT.visible = false;

		return tileTT;
	}

	function setupFinal() {
		camGame.visible = camHUD.visible = false;

		player.canWalk = false;
		canShoot = false;

		finalTimer = 2;


	}
}
