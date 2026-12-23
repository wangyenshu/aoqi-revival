// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper
{
   import flash.geom.Point;
   import flash.utils.getDefinitionByName;
   
   public class SceneOpenerInfo
   {
      
      private var _sceneName:String;
      
      private var _pt:Point;
      
      private var _layer:String;
      
      private var _tips:String;
      
      private var _name:String;
      
      private var _resUrl:String;
      
      private var _cls:String;
      
      public function SceneOpenerInfo(param1:String, param2:Point, param3:String, param4:String, param5:String, param6:String, param7:String)
      {
         super();
         this._sceneName = param1;
         this._pt = param2;
         this._layer = param3;
         this._tips = param4;
         this._name = param5;
         this._resUrl = param6;
         this._cls = param7;
      }
      
      public static function getEtInfoByObj(param1:Object) : SceneOpenerInfo
      {
         return new SceneOpenerInfo(param1["sceneName"],param1["pt"],param1["layer"],param1["tips"],param1["name"],param1["resUrl"],param1["cls"]);
      }
      
      public function get cls() : String
      {
         return this._cls;
      }
      
      public function set cls(param1:String) : void
      {
         this._cls = param1;
      }
      
      public function get resUrl() : String
      {
         return this._resUrl;
      }
      
      public function set resUrl(param1:String) : void
      {
         this._resUrl = param1;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function set name(param1:String) : void
      {
         this._name = param1;
      }
      
      public function get tips() : String
      {
         return this._tips;
      }
      
      public function set tips(param1:String) : void
      {
         this._tips = param1;
      }
      
      public function get layer() : String
      {
         return this._layer;
      }
      
      public function set layer(param1:String) : void
      {
         this._layer = param1;
      }
      
      public function get pt() : Point
      {
         return this._pt;
      }
      
      public function set pt(param1:Point) : void
      {
         this._pt = param1;
      }
      
      public function get sceneName() : String
      {
         return this._sceneName;
      }
      
      public function set sceneName(param1:String) : void
      {
         this._sceneName = param1;
      }
   }
}

