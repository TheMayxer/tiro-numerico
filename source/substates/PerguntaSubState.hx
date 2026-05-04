package substates;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.FlxSubState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxGroup;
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
import flixel.util.FlxColor;
import characters.*;
import backend.*;
import states.*;

typedef Wav = {
    var pergunta:String;
    var opcoes:Array<String>;
    var resposta:String;
};

class PerguntaSubState extends FlxSubState
{
    var perguntas:Array<Wav> = [
        { 
            pergunta: 'Raiz quadrada de 2 é: ',
            opcoes: ['irracional', 'racional', 'inteiro'],
            resposta: 'irracional'
        },
        { 
            pergunta: 'Todos os números INTEIROS estão contidos nos NATURAIS?',
            opcoes: ['sim', 'não'],
            resposta: 'não'
        },
        { 
            pergunta: 'S = {-2, -10/2, -20*0.5},\nB = -10. B está contido no conjunto S?',
            opcoes: ['sim', 'não'],
            resposta: 'sim'
        },
        {
            pergunta: 'Todo número racional multiplicado por um número irracional dá sempre irracional?',
            opcoes: ['sim', 'não'],
            resposta: 'não'
        },
        {
            pergunta: 'Qual dessas opções mostram APENAS números inteiros:',
            opcoes: ['-3, 0, 5, 2.5', '-2, 1, 0, 3', '1, 1/2, 3, 4', '0, 2, 4.5, -1'],
            resposta: '-2, 1, 0, 3'
        },
        {
            pergunta: 'Os números IRRACIONAIS são representados pela letra: ',
            opcoes: ['Z', 'I', 'R', 'Q'],
            resposta: 'I'
        },
        {
            pergunta: 'O conjunto dos números irracionais inclui números como: Raiz de 2 e o numero PI',
            opcoes: ['sim', 'não'],
            resposta: 'sim'
        }
    ];

    var theChoice:FlxTypedGroup<OptionButton>;
    var back:FlxSprite; 
    var bgBack:FlxSprite;
    var conclusion:FlxText;

    var textPergunta:FlxText;
    var timerText:FlxText;
    var curPergunta:Int = 0;
    var choosenQuestion:Wav = null;
    var respode:FlxText;
    var vish = {x:0, y:0};
    var isCorrect:Bool = false;

    public function new () {
        super();

        choosenQuestion = perguntas[FlxG.random.int(0, perguntas.length-1)];

        cameras = [FlxG.cameras.list[FlxG.cameras.list.length-1]];

        bgBack = new FlxSprite();
        bgBack.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        bgBack.alpha = 0;
        FlxTween.tween(bgBack, {alpha:0.65}, 0.5, {ease:FlxEase.expoOut});
        add(bgBack);

        respode = new FlxText(0,40, 0, 'Responda ...', 50);
        respode.scrollFactor.set();
        respode.screenCenter(X);
        add(respode);

        timerText = new FlxText(0,respode.y + respode.height + 20, FlxG.width, '', 30);
        timerText.scrollFactor.set();
        timerText.alignment = 'center';
        add(timerText);

        vish = {
            x: Math.floor(respode.x),
            y: Math.floor(respode.y)
        };

        back = new FlxSprite();
        back.makeGraphic(575, 290, FlxColor.WHITE);
        back.screenCenter();
        back.scrollFactor.set();
        back.y -= 40;
        add(back);

        textPergunta = new FlxText(0,0,back.width, choosenQuestion.pergunta, 35);
        textPergunta.font = Paths.font('comic-sans');
        textPergunta.setPosition(back.x + back.width/2 - textPergunta.width/2, back.y + back.height/2 - textPergunta.height/2);
        textPergunta.color = FlxColor.BLACK;
        textPergunta.alignment = 'center';
        add(textPergunta);

        theChoice = new FlxTypedGroup<OptionButton>();
        add(theChoice);

        for(i in 0...choosenQuestion.opcoes.length) {
            var op = new OptionButton(280+(i*390),back.y + back.height + 30,choosenQuestion.opcoes[i]);
            theChoice.add(op);

            if(i >= 2) {
                var firstMemer = theChoice.members[0].btn;
                op.btn.y = firstMemer.y + firstMemer.height + 30;
                
                if(choosenQuestion.opcoes.length < 4) {
                    op.btn.screenCenter(X);
                    op.resText.setPosition(op.btn.x, op.btn.y + op.btn.height/2 - op.resText.height/2);
                } else {
                    op.setPosition(280+(i*390) - 783, firstMemer.y + firstMemer.height + 30);
                }
                
            }
        }

        conclusion = new FlxText(0,0,0,'',70);
        add(conclusion);

        //theChoice = new Flx
    }

    var timer:Float = 11;
    var answered:Bool = false;
    var fecharTimer:Float = 0;

    override function update(elapsed:Float) {
        super.update(elapsed);

        if(!answered) if(timer>0) timer -= elapsed;

        timerText.text = Std.string(Math.floor(timer));
        //timerText.screenCenter(X);

        respode.setPosition(vish.x + FlxG.random.int(-3,3), vish.y + FlxG.random.int(-3,3));
        respode.angle = 0 + FlxG.random.float(-3,3);

        for(btnG in theChoice.members) {
            if(FlxG.mouse.overlaps(btnG.btn)&&FlxG.mouse.justPressed&&!answered) {
                setupClose(btnG.resStr == choosenQuestion.resposta);
            }
        }

        if(fecharTimer > 0) {
            fecharTimer -= elapsed;

            if(fecharTimer <= 0) {

                for(mfDoom in [conclusion, respode, timerText, back, textPergunta, bgBack]) {
                    FlxTween.cancelTweensOf(mfDoom);
                    FlxTween.tween(mfDoom, {alpha: 0}, 1, {onComplete: function(twn:FlxTween){
                        close();

                        PlayState.diretorBoss.animation.play(isCorrect ? 'irritado' : 'rindo');
                        if(!isCorrect) FlxG.sound.play(Paths.sound('laugh'), 0.4, false);
                        PlayState.attackFinished = true;
                        PlayState.bossAtackTimer = 1;
                    }});
                }

                for(idiot in theChoice.members) {
                    for(skibidi in idiot.members) {
                        FlxTween.tween(skibidi, {alpha: 0}, 1);
                    }
                }
                fecharTimer = 0;

            } 
        }
    }

    function setupClose(acertou:Bool) {
        this.isCorrect = acertou;
        answered = true;

        if(isCorrect) PlayState.diretorBoss.health -= 25;
        else PlayState.player.health -= 25;

        trace(PlayState.diretorBoss.health+' | '+PlayState.player.health);

        conclusion.text = this.isCorrect ? 'ACERTOU!' : 'ERROU!';
        conclusion.screenCenter();
        conclusion.color = this.isCorrect ?FlxColor.GREEN : FlxColor.RED;
        conclusion.scale.set(0,0);
        conclusion.setBorderStyle(OUTLINE, FlxColor.BLACK, 3, 1);
        FlxTween.tween(conclusion, {"scale.x":1,"scale.y":1},1,{ease:FlxEase.circOut});

        fecharTimer = 2;
    }
}

class OptionButton extends FlxGroup 
{
    public var resStr = '';
    public var btn:FlxSprite;
    public var resText:FlxText;

    public function new(x:Float, y:Float, txt:String) {
        super();

        this.resStr = txt;

        btn = new FlxSprite(x,y, Paths.image('botao'));
        btn.scrollFactor.set();
        add(btn);

        resText = new FlxText(x,y,btn.width,txt,30);
        resText.font = Paths.font('comic-sans');
        resText.alignment = 'center';
        resText.y = btn.y + btn.height/2 - resText.height/2;
        //resText.setPosition(btn.x + btn.width/2 - resText.width/2, btn.y + btn.height/2 - resText.height/2);
        resText.color = FlxColor.BLACK;
        resText.scrollFactor.set();
        add(resText);

    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        btn.scale.set(
            FlxMath.lerp(btn.scale.x, FlxG.mouse.overlaps(btn) ? 0.9 : 1, elapsed*8),
            FlxMath.lerp(btn.scale.y, FlxG.mouse.overlaps(btn) ? 0.9 : 1, elapsed*8),
        );

        resText.scale.set(btn.scale.x, btn.scale.y);
    }

    public function setPosition(x:Float, y:Float) {
        btn.setPosition(x,y);
        resText.setPosition(btn.x + btn.width/2 - resText.width/2, btn.y + btn.height/2 - resText.height/2);
    }
}