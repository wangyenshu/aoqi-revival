// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.flower
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.region.Translator;
   
   public class Flower extends Material
   {
      
      private var _poularity:int;
      
      private var _dailyPopularityLimit:int;
      
      private var _sendValue:int;
      
      private var _charm:int;
      
      private var _words:String;
      
      private var _sysMsg:String;
      
      private var _msgType:int;
      
      public function Flower(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:String, param8:String, param9:int, param10:int, param11:Boolean, param12:int, param13:int, param14:Boolean, param15:int, param16:String, param17:String = "")
      {
         super(param1,MaterialTypes.FLOWER_ITEM,param2,param13,param12,param14,param15,param11,param10,param16,param17);
         this._poularity = param3;
         this._dailyPopularityLimit = param4;
         this._sendValue = param5;
         this._charm = param6;
         this._words = param7;
         this._sysMsg = param8;
         this._msgType = param9;
      }
      
      public function get poularity() : int
      {
         return this._poularity;
      }
      
      public function get dailyPopularityLimit() : int
      {
         return this._dailyPopularityLimit;
      }
      
      public function get sendValue() : int
      {
         return this._sendValue;
      }
      
      public function get charm() : int
      {
         return this._charm;
      }
      
      public function get words() : String
      {
         return Translator.translate(this._words);
      }
      
      public function get sysMsg() : String
      {
         return this._sysMsg;
      }
      
      public function get msgType() : int
      {
         return this._msgType;
      }
      
      private function compile() : void
      {
         var _loc1_:FlowerTypes = null;
         var _loc2_:FlowerMsgTypes = null;
         var _loc3_:UserFlower = null;
      }
   }
}

