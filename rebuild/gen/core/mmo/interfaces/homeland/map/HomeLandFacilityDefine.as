// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   import mmo.region.Translator;
   
   public class HomeLandFacilityDefine implements HomeLandMapObjectDefine
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _column:int;
      
      private var _row:int;
      
      private var _style:int;
      
      private var _maxOwnNum:int;
      
      private var _needHomeLandLevel:int;
      
      private var _hlb:int;
      
      private var _maxLevel:int;
      
      private var _levelDefines:Array = [];
      
      public function HomeLandFacilityDefine(param1:XML)
      {
         var _loc3_:XML = null;
         super();
         this._id = param1["id"];
         this._name = param1["name"];
         this._column = param1["column"];
         this._row = param1["row"];
         this._style = param1["style"];
         this._maxOwnNum = param1["maxOwnNum"];
         this._needHomeLandLevel = param1["needHomeLandLevel"];
         this._hlb = param1["hlb"];
         this._maxLevel = param1["maxLevel"];
         var _loc2_:XMLList = param1.child("ld");
         for each(_loc3_ in _loc2_)
         {
            this._levelDefines[int(_loc3_["level"])] = new HomeLandFacilityLevelDefine(_loc3_);
         }
      }
      
      public function get type() : int
      {
         return HomeLandMapObjectType.FACILITY;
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
         return HomeLandGoodsType.ONLY_HLB;
      }
      
      public function get diamond() : int
      {
         return 0;
      }
      
      public function get diamond4Vip() : int
      {
         return 0;
      }
      
      public function get hlb() : int
      {
         return this._hlb;
      }
      
      public function get hlb4Vip() : int
      {
         return this._hlb;
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
      }
      
      public function level(param1:int) : HomeLandMapObjectLevelDefine
      {
         return this._levelDefines[param1];
      }
      
      public function levelX(param1:int) : HomeLandFacilityLevelDefine
      {
         return this._levelDefines[param1];
      }
   }
}

