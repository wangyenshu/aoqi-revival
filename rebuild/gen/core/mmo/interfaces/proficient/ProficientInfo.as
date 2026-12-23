// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.proficient
{
   import mmo.region.Translator;
   
   public class ProficientInfo
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _attr:int;
      
      private var _desc:String;
      
      private var _power:String;
      
      private var _steady:String;
      
      private var _upgrade:String;
      
      private var _levelInfo:Vector.<ProficientLevel>;
      
      public function ProficientInfo(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:XMLList)
      {
         var _loc9_:XML = null;
         super();
         this._id = param1;
         this._name = param2;
         this._desc = param4;
         this._power = param5;
         this._steady = param7;
         this._upgrade = param6;
         this._attr = parseInt(param3);
         this._levelInfo = new Vector.<ProficientLevel>();
         for each(_loc9_ in param8)
         {
            this._levelInfo.push(new ProficientLevel(_loc9_));
         }
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get levelInfo() : Vector.<ProficientLevel>
      {
         return this._levelInfo;
      }
      
      public function get power() : String
      {
         return this._power;
      }
      
      public function get steady() : String
      {
         return this._steady;
      }
      
      public function get upgrade() : String
      {
         return this._upgrade;
      }
      
      public function get attr() : int
      {
         return this._attr;
      }
   }
}

