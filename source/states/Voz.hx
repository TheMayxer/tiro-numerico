package states;

import flixel.FlxState;
import flixel.addons.text.FlxTypeText;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.FlxG;
import flixel.input.keyboard.FlxKey;
import backend.*;
import flixel.math.FlxMath;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.util.typeLimit.NextState;

class Voz extends FlxState
{
    var curFala:Int = 0;
    var curDialog:Int = 0;
    var text:FlxTypeText;
    var ConversaStarted:Bool = false;
    var TimerToStart:Float = 1.5;

    var bar:FlxSprite;

    var lettersGroup:FlxTypedGroup<FlxText>;
    var umNome:FlxSpriteGroup;
    var lettersArray = [];

    var warning:FlxText;

    var groupTotalWidth:Float = 0;
    var newY:Float = 0;

    var nextDestination:NextState = null;

    public static var playerName:String = '';

    var falas:Array<Array<String>> = [];
    public function new(curDialog:Int, nextDestination:NextState) {
        super();
        this.curDialog = curDialog;
        this.nextDestination = nextDestination;
    }

    override function create() {

        if(FlxG.sound.music != null) FlxG.sound.music.stop();
        FlxG.sound.playMusic(Paths.music('half'), 0.7, true);
        FlxG.sound.music.pitch = 0.8;

        initFalas();

        text = new FlxTypeText(0,0,FlxG.width,'', 30);
        text.alignment = 'center';
        text.screenCenter(Y);
        add(text);

        bar = new FlxSprite(text.x, text.y + text.height + 10);
        bar.makeGraphic(25*30, 5, FlxColor.WHITE);
        bar.scale.x = 0;
        bar.screenCenter(X);
        add(bar);

        lettersGroup = new FlxTypedGroup<FlxText>();
        add(lettersGroup);
        
        newY = text.y;

        warning = new FlxText(5,0,0, 'Seu nome deve ter no máximo 25 letras...', 30);
        warning.color = 0xFFFF0000;
        warning.alpha = 0;
        warning.y = FlxG.height - warning.height - 5;
        warning.scrollFactor.set();
        add(warning);

        super.create();
    }

    var erased:Bool = false;
    var totalX:Float = 0;
    var newScale:Float = 0;
    var isInsertinName:Bool = false;
    var TimerToLeave:Float = 0;

    override function update(elapsed:Float) {
        super.update(elapsed);

        

        if(TimerToStart > 0 && !ConversaStarted) {

            TimerToStart -= elapsed;

            if(TimerToStart <= 0) {
                TimerToStart = 0;

                ConversaStarted = true;
                changeFala();

            }
        }

        isInsertinName = curDialog == 0 && curFala == 3;
        
        if(ConversaStarted) {
            for(key in ShitKeys.totalKeys.keys()) {
            
                if(isInsertinName && FlxG.keys.anyJustPressed([key])) {
                    if(lettersArray.length < 25) {
                        var newLetter = ShitKeys.totalKeys[key];
                        lettersArray.push(newLetter);
                        addLetter(newLetter);
                    } else warning.alpha = 1;
                }
            }

            //gulosos
            if(FlxG.keys.justPressed.BACKSPACE && lettersArray.length > 0 && !erased) {
                lettersArray.pop();
                removeLetter();
                erased = true;
            }

            if(FlxG.keys.justReleased.BACKSPACE && erased) erased = false;

            if(FlxG.keys.justPressed.ENTER) {
                if(isInsertinName) {
                    if(lettersArray.length > 0) {
                        for(letter in lettersArray) playerName += letter;
                        falas[0][4] = '$playerName ...'; 
                        changeFala(1);  
                    }
                } else {
                    changeFala(1);
                }
            }

            newY = FlxG.height/2 - 30/2 - (isInsertinName ? 55 : 0);
            newScale = (isInsertinName ? 1 : 0);

            if(warning.alpha > 0) warning.alpha -= elapsed;

            warning.setPosition(
                5 + FlxG.random.float(-3, 3),
                FlxG.height - warning.height - 5 - FlxG.random.float(-3, 3)
            );

            warning.angle = FlxG.random.float(-0.5, 0.5);
        }

        text.y = FlxMath.lerp(text.y, newY, elapsed*8);
        bar.scale.x = FlxMath.lerp(bar.scale.x, newScale, elapsed*8);

        if(TimerToLeave > 0) {
            TimerToLeave -= elapsed;

            if(TimerToLeave <= 0) {
                FlxG.switchState(nextDestination);
                TimerToLeave = 0;
            }
        }
        
    }

    function changeFala(?num:Int = 0) {
        if(curFala != falas[curDialog].length-1) {
            curFala += num;
            text.resetText(falas[curDialog][curFala]);
            text.start(0.05);

            if(curFala == 4) lettersGroup.forEachExists((txt:FlxText)->txt.visible = false);

        } else {
            FlxG.sound.music.fadeOut(1, 0, (_)-> FlxG.sound.music.stop());
            FlxG.camera.fade(FlxColor.BLACK, 1, false);
            TimerToLeave = 2;
        }

    }

    function addLetter(key:String) {
        var ltr = new FlxText(0,0,0,key,30);
        var tralalero = lettersGroup.members[lettersGroup.length-1];
        ltr.x = tralalero != null ? tralalero.x + tralalero.width + 1 : bar.x;
        ltr.screenCenter(Y);
        ltr.ID = lettersGroup.length;
        ltr.scrollFactor.set();
        lettersGroup.add(ltr);
    }

    function removeLetter() {
        var lastLetter = lettersGroup.members[lettersGroup.length-1];
        lettersGroup.remove(lastLetter, true);
        lastLetter.destroy();

        lettersGroup.forEachExists(function(txt:FlxText){
            for(i in 0...lettersGroup.length) txt.ID = i;
        });

    }

    function initFalas() {
        falas = [
            [
                'Olá',
                'É bom ver você por aqui',
                'Mas antes de qualquer coisa',
                'Por favor, diga-me o seu nome',
                '$playerName ...',
                'Um bom nome',
                'Enfim, já que está aqui',
                'Preciso lhe informar sobre uma coisa',
                'O mundo vem correndo perigo, e precisamos que você ajude.',
                'Não há tempo para explicar, então precisa ser rápido',
                'Acho que vai conseguir lidar com isso',
                'Então, até breve.'
            ],
            [
                ''
            ]
        ];
    }
}