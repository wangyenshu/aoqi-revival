// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   import mmo.region.Translator;
   
   public class HomeLandDecorateDefine implements HomeLandMapObjectDefine
   {
      
      private var _type:int;
      
      private var _id:int;
      
      private var _name:String;
      
      private var _column:int;
      
      private var _row:int;
      
      private var _style:int;
      
      private var _maxOwnNum:int;
      
      private var _needHomeLandLevel:int;
      
      private var _goodsType:int;
      
      private var _diamond:int;
      
      private var _diamond4Vip:int;
      
      private var _hlb:int;
      
      private var _hlb4Vip:int;
      
      private var _maxLevel:int;
      
      private var _levelDefines:Array = [];
      
      public function HomeLandDecorateDefine(param1:XML, param2:int)
      {
         var _loc4_:XML = null;
         super();
         this._type = param2;
         this._id = param1["id"];
         this._name = param1["name"];
         this._column = param1["column"];
         this._row = param1["row"];
         this._style = param1["style"];
         this._maxOwnNum = param1["maxOwnNum"];
         this._needHomeLandLevel = param1["needHomeLandLevel"];
         this._goodsType = param1["goodsType"];
         this._diamond = param1["diamond"];
         this._diamond4Vip = param1["diamond4Vip"];
         this._hlb = param1["hlb"];
         this._hlb4Vip = param1["hlb4Vip"];
         this._maxLevel = param1["maxLevel"];
         var _loc3_:XMLList = param1.child("ld");
         for each(_loc4_ in _loc3_)
         {
            this._levelDefines[int(_loc4_["level"])] = new HomeLandDecorateLevelDefine(_loc4_);
         }
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get column() : int
      {
         return this._column;
      }
      
      public function get row() : int
      {
         return this._row;
      }
      
      public function get style() : int
      {
         return this._style;
      }
      
      public function get maxOwnNum() : int
      {
         return this._maxOwnNum;
      }
      
      public function get needHomeLandLevel() : int
      {
         return this._needHomeLandLevel;
      }
      
      public function get goodsType() : int
      {
         return this._goodsType;
      }
      
      public function get diamond() : int
      {
         return this._diamond;
      }
      
      public function get diamond4Vip() : int
      {
         return this._diamond4Vip;
      }
      
      public function get hlb() : int
      {
         return this._hlb;
      }
      
      public function get hlb4Vip() : int
      {
         return this._hlb4Vip;
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
      }
      
      public function level(param1:int) : HomeLandMapObjectLevelDefine
      {
         return this._levelDefines[param1];
      }
      
      public function levelX(param1:int) : HomeLandDecorateLevelDefine
      {
         return this._levelDefines[param1];
      }
   }
}

