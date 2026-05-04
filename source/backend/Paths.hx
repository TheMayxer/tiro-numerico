package backend;

import openfl.Assets;

class Paths {
    public static function image(key:String) {
        return 'assets/images/'+key+'.png';
    }
    public static function sound(key:String) {
        return 'assets/sounds/'+key+'.ogg';
    }
    public static function map(key:String) {
        return 'assets/images/maps/'+key+'/'+key+'.json';
    }
    public static function music(key:String) {
        return 'assets/music/'+key+'.ogg';
    }
    public static function font(key:String) {
        return 'assets/fonts/'+key+'.ttf';
    }
    public static function getText(key:String) {
        return Assets.getText('assets/data/'+key);
    }
}