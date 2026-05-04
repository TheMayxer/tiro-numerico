package characters;

import flixel.FlxG;
import backend.Paths;
import flixel.FlxSprite;
import states.PlayState;
import flixel.util.FlxColor;
import flixel.path.FlxPath;
import flixel.math.FlxPoint;
import flixel.tile.FlxTilemap;
import flixel.group.FlxSpriteGroup;


class OtherEnemy extends FlxSpriteGroup
{
    public var collisor:FlxSprite;
    public var char:FlxSprite;

    public var actualConj:String = '';
    
    public var shouldFollowPlayer:Bool = true;

    var map:Map<String, Int> = [
        "irracional" => 6,
        "natural" => 1,
        "racional" => 0,
        "inteiro" => 0
    ];

    public function new(x:Float, y:Float) {
        super();

        var name = PlayState.conjuntos[FlxG.random.int(0, PlayState.conjuntos.length-1)];
        var num = FlxG.random.int(0, map[name]);
        actualConj = name; //demorei 30 minutos pra chegar nessa conclusao que tava embaixo do meu nariz

        collisor = new FlxSprite(x,y);
        collisor.makeGraphic(70,70,FlxColor.TRANSPARENT);
        add(collisor);

        char = new FlxSprite(x,y,Paths.image('conjuntos/numeros/'+name+"/"+num));
        char.y = collisor.y - char.height/2;
        char.x = collisor.x + collisor.width/2 - char.width/2;
        add(char);
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        char.setPosition(
            collisor.x + collisor.width/2 - char.width/2,
            collisor.y - char.height/2
        );


    }

    //sonic o ouriço
    public function followPlayer(player:Player, tileMap:FlxTilemap) {

        var plyPath:FlxPath = new FlxPath();

        var points:Array<FlxPoint> = [];

        points = tileMap.findPath(
            new FlxPoint(collisor.x + collisor.width / 2, collisor.y + collisor.height/2),
            new FlxPoint(player.collisor.x + player.collisor.width / 2, player.collisor.y + player.collisor.height/2),
            NONE,
            NORMAL
        );
        plyPath.start(points, 160, FORWARD);

        if(!shouldFollowPlayer) plyPath.cancel();

        collisor.path = plyPath;
    }

    public function damagePlayer(player:Player) {
        if(char.overlaps(player.char)){
            if(player.canBeHit){
                FlxG.sound.play(Paths.sound('damage'), 0.7, false);
                player.canBeHit = false;
                player.health -= 10;
            }
        }
    }
}