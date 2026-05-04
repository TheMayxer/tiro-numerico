package backend;

import haxe.Json;
import sys.io.File;
import flixel.math.FlxMath;

typedef MapInfos = {
	var playerPos:Array<Float>;
	var enemyPositions:Array<Array<Float>>;
    var TILE_SIZE:Int;
    var exitBlockPos:Array<Float>;
}

class MapManager 
{
    //public static var lastCurMapIndex:Int;
    public static var curMapIndex:Int = 0;
    
    public static var mapInformations:MapInfos = {
        playerPos: [0,0],
        enemyPositions: [],
        TILE_SIZE: 16,
        exitBlockPos: []
    };
    public static var totalMaps:Array<String> =[
        'entrada',
        'quadra',
        'patio',
        'diretor'
    ];

    public static var curMap:String = 'entrada';

    public static var playerPos:Array<Float> = [];
    public static var enemyPositions:Array<Array<Float>> = [];
    public static var exitBlockPos:Array<Float> = [];
    public static var tile_Size:Int = 0;

    public static function loadMap(key:String) {
        curMap = key;
        mapInformations = Json.parse(File.getContent(Paths.map(key)));
        playerPos = mapInformations.playerPos;
        enemyPositions = mapInformations.enemyPositions;
        tile_Size = mapInformations.TILE_SIZE;
        exitBlockPos = mapInformations.exitBlockPos;
    }

    public static function changeMap() {
        curMapIndex ++;
        curMapIndex = Std.int(FlxMath.bound(curMapIndex, 0, totalMaps.length-1)); // nao sei por que
        loadMap(totalMaps[curMapIndex]);
    }
}