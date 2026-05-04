package substates;

import flixel.FlxSubState;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.FlxSprite;
import flixel.addons.text.FlxTypeText;
import states.*;
import backend.*;

class DialogueSubState extends FlxSubState
{
    public static var curDialogue:Int = 0;
    public static var curFala:Int = 0;

    public var dialogues = [ //sim dialogo todo hardcoded vai se fuder
        {
            characters : [["neymar-fan", "true"],["player", "false"]],
            falas : [
                ["neymar-fan", "Fala aí", ""],
                ["player", "Eai", ""],
                ["neymar-fan", "Quem é tu?", "desconfiado"],
                ["player", 'Eu sou ${Voz.playerName}', ""],
                ["neymar-fan", "Caramba!", "confiante"]
            ]
        },
        {
            characters : [["pico", "true"], ["player", "false"]], //[[nome do personagem, ele fica no lado direto da tela]]
            falas : [ //[nome do personagem, sua fala oxi porra]
                ["pico", "mano me ajuda pelo amor de Deus" ,""],
                ["player", "rapaz o que tu ta fazendo aí", ""],
                ["pico", "é que eu nao sei o que tô fazendo", ""],
                ["player", "come feijão com farinha", ""],
                ["pico", "pode ser (eu acho)", ""],
                ["pico", "mas como isso vai me ajudar?", ""],
                ["player", "aceita que doi menos", ""],
                ["pico", "aham", ""]
            ]
        },
        {
            characters : [["oi", "true"], ["player", "false"]], //[[nome do personagem, ele fica no lado direto da tela]]
            falas : [ //[nome do personagem, sua fala oxi porra]
                ["oi", "oi" ,""],
                ["player", "oi", ""],
                ["oi", "posso falar?", ""],
                ["player", "não", ""],
                ["oi", "não me deixaram falar",""]
            ]
        },
        {
            characters : [["bola", "true"], ["player", "false"]],
            falas : [
                ["bola", "pare de dar tiros gulosos", ""],
                ["player", "vish, por que?", ""],
                ["bola", "Deseja aceitar os cookies do site?", ""],
                ["player", "cinco patinhos foram passear", ""],
                ["bola", "oloco", ""]
            ]
        },
        {
            characters : [["bixao","true"],["player", "false"]],
            falas : [
                ["player", 'Fala aí diretor', ''],
                ["bixao", 'Não achei que conseguiria', 'virado'],
                ["player", "Conseguiria o que?", ''],
                ["bixao", " Matar todos eles", "virado"],
                ["player", "Bem, eu consegui. Agora, eu ganho pagamento ou recompensa? O narrador do jogo não falou sobre isso", ""],
                ["bixao", "Você é um garoto esperto, sabia?", 'virado'],
                ["player", "Eu... tenho 30 anos, senhor", ""],
                ["bixao", "Você se acha o mais forte que todos né? Racionais, irracionais, naturais, inteiros, todos mortos agora. Mas você esqueceu de uma pessoa...", "virado"],
                ["player", "Números reais?", ""],
                ["bixao", "SIM! SOU EU! OS NÚMEROS REAIS!", ""],
                ["player", "E o caba vai endoidar, é?", ""],
                ["bixao", "EU SOU MAIS FORTE QUE TODOS ELES! EU SOU MELHOR! EU SOU MELHOR!", ""],
                ["player", "EU IREI ACABAR CONTIGO!", ""],
            ]
        }
    ];

    public var icon:FlxSprite;
    public var text:FlxTypeText;
    public var lastCharacter:String = '';
    public var backDialog:FlxSprite;
    public var enter:FlxSprite;
    public var closeCallBack:Void -> Void;
    var mainPosY:Float = 0;

    public function new(actualDialogue:Int, ?closeCallBack:Void -> Void) {
        super();

        curDialogue = 0;

        this.closeCallBack = closeCallBack;
        if(Tutorial.curFala == 9) for(me in [Tutorial.box, Tutorial.text]) FlxTween.tween(me, {"scale.x":0,"scale.y":0,alpha:0},1,{ease:FlxEase.quartOut});

        cameras = [FlxG.cameras.list[FlxG.cameras.list.length-1]];

        curDialogue = actualDialogue;

        var back = new FlxSprite();
        back.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        back.alpha = 0.0;
        FlxTween.tween(back, {alpha:0.54},1);
        add(back);

        backDialog = new FlxSprite();
        backDialog.loadGraphic(Paths.image('dialogue/backDialog'));
        backDialog.screenCenter(Y);
        add(backDialog);

        var barHeight = 150;
        for(i in 0...2) {
            var bar = new FlxSprite();
            bar.makeGraphic(FlxG.width, barHeight, FlxColor.BLACK);
            bar.setPosition(0, i > 0 ? FlxG.height : -barHeight);
            
            FlxTween.tween(bar, {y: (i > 0 ? FlxG.height-bar.height : 0)},1,{ease:FlxEase.quintOut});
            add(bar);
        }

        icon = new FlxSprite();
        icon.loadGraphic(Paths.image('pico'));
        icon.screenCenter(Y);
        //FlxTween.tween(icon, {x: FlxG.width - icon.width - 40},1,{ease:FlxEase.quartOut});
        add(icon);

        text = new FlxTypeText(10,FlxG.height+barHeight,FlxG.width,dialogues[curDialogue].falas[curFala][1], 30);
        text.start(0.05);
        FlxTween.tween(text, {y: FlxG.height-barHeight+10},1,{ease:FlxEase.quartOut});
        add(text);

        enter = new FlxSprite(0,0,Paths.image('enter'));
        enter.setPosition(FlxG.width - enter.width - 20, 70);
        add(enter);

        mainPosY = icon.y;

        changeFala();
    }

    var iTime:Float = 0;
    override function update(elapsed:Float) {
        super.update(elapsed);

        iTime += elapsed;

        enter.x = FlxG.width - enter.width - 20 + Math.sin(iTime*1.2)*5;

        if(FlxG.keys.justPressed.ENTER) curFala < dialogues[curDialogue].falas.length-1 ? changeFala(1) : setupClose();
            
        icon.y = mainPosY + Math.sin(iTime*2)*7;
        icon.angle = Math.cos(iTime*2)*7;

    }

    function setupClose() {
        close();
        curFala = 0;
        if(closeCallBack!=null) closeCallBack();
    }

    function changeFala(?num:Int = 0) {
        curFala += num;

        var str = dialogues[curDialogue].falas[curFala][0];
        var emotion = dialogues[curDialogue].falas[curFala][2];

        text.resetText(dialogues[curDialogue].falas[curFala][1]);
        text.start(0.05);
                    
        for(none in dialogues[curDialogue].characters) {
            if(none.contains(str)) {
                var isRight = parseBool(none[1]);
                
                if(lastCharacter != str) {
                    backDialog.flipX = !isRight;
                    backDialog.x = isRight? FlxG.width : -backDialog.width;

                    FlxTween.cancelTweensOf(backDialog);
                    FlxTween.tween(backDialog, {x: (isRight ? FlxG.width - backDialog.width+35 : 0-35)},1,{ease:FlxEase.quintOut});

                    var prefix:String = emotion == "" ? "normal" : emotion;
                    icon.loadGraphic(Paths.image("dialogue/"+str+"/"+prefix));
                    icon.updateHitbox();
                    icon.x = isRight ? FlxG.width+icon.width : -icon.width;
                    icon.screenCenter(Y);

                    mainPosY = icon.y;
                    FlxTween.cancelTweensOf(icon);
                    FlxTween.tween(icon, {x: (isRight ? FlxG.width - icon.width - 40: 40)},1,{ease:FlxEase.quartOut});

                    lastCharacter = str;
                }
            }
        } 
    } //acho que esse sistema de dialogo vai servir de alguma coisa

    function parseBool(str:String):Bool {
        return str.toLowerCase() == "true";
    }
}