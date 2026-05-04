// package characters;

// import flixel.FlxG;
// import flixel.FlxSprite;
// import flixel.math.FlxPoint;
// import flixel.path.FlxPath;
// import flixel.tweens.FlxEase;
// import flixel.tweens.FlxTween;
// import flixel.util.FlxColor;
// import openfl.Assets;
// import flixel.tile.FlxTilemap;
// import flixel.tile.FlxBaseTilemap;
// import flixel.group.FlxSpriteGroup;
// import backend.*;
// import substates.*;
// import states.*;


// class Enemy extends FlxSpriteGroup
// {
//     var map:Map<String, Array<Int>> = [
//         "irracional" => 6,
//         "natural" => 1,
//         "racional" => 0,
//         "inteiro" => 0
//     ];

//     public var health:Int = 3;
//     public var isActive:Bool = true;
//     public var shouldFollowPlayer:Bool = false;
//     public var char:FlxSprite;
//     public var collisor:FlxSprite;

//     public var actualConj:String = '';

//     public function new(x:Float, y:Float) {
//         super(x,y);

//         collisor = new FlxSprite(x,y).makeGraphic(70,70,FlxColor.TRANSPARENT);
//         add(collisor);

//         var name = PlayState.conjuntos[FlxG.random.int(0, PlayState.conjuntos.length-1)];
//         var num = FlxG.random.int(0, map[name]);
//         var img = map[name][num]; 
//         actualConj = name; //demorei 30 minutos pra chegar nessa conclusao que tava embaixo do meu nariz

//         char = new FlxSprite(x,y,Paths.image('conjuntos/numeros/'+name+"/"+img));
//         char.y = y - char.height/2;
//         add(char);
//         //meu deus do ceu
//     }

//     var plyPath = new FlxPath();

//     override function update(elapsed:Float) {
//         super.update(elapsed);

//         char.setPosition(x, y - char.height/2);
        
//     }

//     override function draw() {

//         //char.setPosition(x, y - char.height/2);

//         char.draw();
//         super.draw();
//     }

//     public function thingsWithPlayer(player:Player, ?whichConj:String, ?tilemap:FlxTilemap) {

//         var points:Array<FlxPoint> = [];

//         if(tilemap!=null) {
//             points = tilemap.findPath(
//                 new FlxPoint(collisor.x + collisor.getMidpoint().x, collisor.getMidpoint().y), 
//                 new FlxPoint(player.collisor.x + player.collisor.getMidpoint().x, player.collisor.y + player.collisor.getMidpoint().y) , 
//                 NONE, 
//                 NORMAL
//             );
//         }

//         if(isActive && points.length > 0) {
//             plyPath.start(points, FlxG.random.float(50, 150),FlxPathType.FORWARD);
//         } else plyPath.cancel();

//         this.path = plyPath;
        
        
//         if(char.overlaps(player.char)) {
//             if(player.canBeHit) {
//                 player.canBeHit = false;
//                  FlxTween.num(player.health, player.health-10, 1, {ease: FlxEase.quintOut}, function (value:Float):Void {
//                     player.health = value;
//                 });
//             }

//             if(whichConj!=null) whichConj = actualConj;
//         }
        
        
//     }
// }