package states;

import flixel.FlxState;
import flixel.addons.text.FlxTypeText;
import flixel.FlxSprite;
import flixel.FlxG;
import flixel.group.FlxSpriteGroup;
import flixel.util.FlxColor;
import backend.*;

class Cutscene extends FlxState
{
    var img:FlxSprite;
    var barGroup:FlxSpriteGroup;
    var curImg:Int = 0;
    var curFala:Int = 0;
    var lastCurImg:Int;
    var typeText:FlxTypeText;
    var enter:FlxSprite;

    var whichCuts:Int = 0;

    var falas:Array<Array<Array<Dynamic>>> = [
        [
            ["5 de fevereiro - China, Ohrochinahinahyno", 0],
            ["Na fábrica de materiais escolares, Irônica LTDA, na cidade de Ohrochinahinahyno na China", 0],
            ["houve um vazamento de material radioativo perto do local onde cadernos escolares eram fabricados...", 1],
            ["os trabalhadores foram consumidos com essa radiação", 2],
            ["Que passou:", 2],
            ["Pros cadernos", 3],
            ["Para a distribuição", 4],
            ["Lojas", 5],
            ["E escolas.", 6],

            ["17 de fevereiro - Brasil, Santo Angelus", 7],
            ["Alguns dias depois, todos os cadernos foram vendidos, e todos os alunos da Escola do Mar, a escola mais privilegiada de classe alta de Santo Angelus, receberam um dos cadernos da Irônica.", 7],
            ["Nas 11:10 de terça feira 50 segundos depois da aula de história, os alunos estavam ansiosos pela chegada do professor de matemática John Marks", 8],
            ["Até que os números anotados no caderno pularam da mesa e começaram a comer os estudantes... literalmente.", 9],
            ["Você, sim, VOCÊ MESMO AÍ", 10],
            ["é um recrutado para matar todos os números e acabar com tudo isso aí.", 10],
            ["Agora, COMECE.", 10],
        ],
        [
            ["Então... Você é o John Marks?"],
            ["Sim ... me leve pro ... hospital"],
            ["Eu vou te ajudar!"]
        ]
    ];

    public function new(whichCuts:Int) {
        super();
        this.whichCuts = whichCuts;
    }

    override function create() {

        MapManager.curMap == 'entrada';
        MapManager.curMapIndex = 0;

        FlxG.sound.music.stop();

        FlxG.camera.fade(FlxColor.BLACK, 1, true);

        img = new FlxSprite();
        img.loadGraphic(Paths.image('cutscene/$whichCuts/0'));
        add(img);

        barGroup = new FlxSpriteGroup();
        add(barGroup);

        for(i in 0...2) {
            var bar = new FlxSprite();
            bar.makeGraphic(FlxG.width, 150, FlxColor.BLACK);
            bar.setPosition(0, i > 0 ? FlxG.height-bar.height : 0);
            barGroup.add(bar);
        }

        typeText = new FlxTypeText(10, barGroup.members[1].y + 10, FlxG.width, whichCuts == 0 ? falas[whichCuts][0][0] : '', 30);
        if(whichCuts == 0) typeText.start(0.05);
        typeText.sounds = getClickSounds();
        add(typeText);

        enter = new FlxSprite(0,0,Paths.image('enter'));
        enter.setPosition(FlxG.width - enter.width - 20, 70);
        add(enter);

        super.create();
    }

    var isLeaving:Bool = false;
    var iTime:Float = 0;
    override function update(elapsed:Float) {
        super.update(elapsed);

        iTime += elapsed;

        enter.x = FlxG.width - enter.width - 20 + Math.sin(iTime*1.2)*5;
        
        if(whichCuts == 0) {
            if(FlxG.keys.justPressed.ENTER) {
                if(curFala < falas[whichCuts].length-1 && !isLeaving) {

                    changeFala();

                    resetText();
                } else {
                    enter.visible = typeText.visible = false;
                    isLeaving = true;
                    FlxG.camera.fade(FlxColor.BLACK, 2, false, ()-> FlxG.switchState(PlayState.new));
                }  
            }
        } else {
            if(FlxG.keys.justPressed.ENTER) {
                if(curFala < 8) {
                    //curImg ++;
                    changeFala();

                    if(curFala >= 6 && curFala <= 8) resetText();
                    else typeText.visible = false;
                } else {
                    img.loadGraphic(Paths.image('cutscene/1/9'));
                    enter.visible = typeText.visible = false;
                    isLeaving = true;
                    FlxG.sound.playMusic(Paths.music('gentleman'), 0.8, false);
                    FlxG.sound.music.fadeIn(9, 0.8, 0.0);
                    FlxG.camera.fade(FlxColor.BLACK, 8, false, ()-> lime.app.Application.current.window.close());
                }  
            } 
        }

    }

    function resetText() {
        if(!typeText.visible) typeText.visible = true;
        var txt:String = (whichCuts == 0 ? falas[whichCuts][curFala][0] : falas[whichCuts][curFala-6][0]);
        typeText.resetText(txt);
        typeText.start(0.05);
    }

    function changeFala() {
        curFala ++;
        img.loadGraphic(Paths.image('cutscene/$whichCuts/'+ (whichCuts == 0 ? falas[whichCuts][curFala][1] : curFala)));
    }

    function getClickSounds() {
        var list:Array<flixel.sound.FlxSound> = [];

        for(i in 0...3) {
            var sound = FlxG.sound.load(Paths.sound('clicks/click'+(i+1)), 0.1);
            list.push(sound);
        }

        return list;
    }
}