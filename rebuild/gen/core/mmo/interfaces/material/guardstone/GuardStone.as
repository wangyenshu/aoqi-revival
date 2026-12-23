// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.guardstone
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class GuardStone extends Material
   {
      
      private static const PROPERTY_TYPE:Array = ["物攻","物防","魔攻","魔防","超攻","超防","生命"];
      
      private static const QUALITY_COLOR:Array = ["#0FF000","#3265FF","#FF00FF"];
      
      private var _qualityLevel:int;
      
      private var _addPropertyType:int;
      
      private var _redeucePropertyType:int;
      
      private var _addMaxValue:int;
      
      private var _redeuceMaxValue:int;
      
      public function GuardStone(param1:int, param2:String, param3:int, param4:String, param5:int, param6:Boolean, param7:int, param8:int, param9:Boolean, param10:int, param11:String)
      {
         param2 = String(param2.split("-")[0]);
         this._qualityLevel = param3;
         var _loc12_:Array = param4.split("#");
         var _loc13_:String = _loc12_[0];
         var _loc14_:String = _loc12_[1];
         this._addPropertyType = PROPERTY_TYPE.indexOf(String(_loc13_.split("+")[0])) + 1;
         this._redeucePropertyType = PROPERTY_TYPE.indexOf(String(_loc14_.split("-")[0])) + 1;
         this._addMaxValue = int(_loc13_.split("+")[1]);
         this._redeuceMaxValue = int(_loc14_.split("-")[1]);
         super(param1,MaterialTypes.GUARD_STONE,param2,param8,param7,param9,param10,param6,param5,param11);
      }
      
      public function get qualityLevel() : int
      {
         return this._qualityLevel;
      }
      
      public function get addPropertyType() : int
      {
         return this._addPropertyType;
      }
      
      public function get redeucePropertyType() : int
      {
         return this._redeucePropertyType;
      }
      
      public function get addPropertyName() : String
      {
         return PROPERTY_TYPE[this._addPropertyType - 1];
      }
      
      public function get reducePropertyName() : String
      {
         return PROPERTY_TYPE[this._redeucePropertyType - 1];
      }
      
      public function getAddPropertyValue(param1:int) : int
      {
         return int(Math.ceil(this._addMaxValue * param1 / 100));
      }
      
      public function getReducePropertyValue(param1:int) : int
      {
         return int(Math.ceil(this._redeuceMaxValue * param1 / 100));
      }
      
      public function get nameWithQuality() : String
      {
         var _loc1_:String = QUALITY_COLOR[this._qualityLevel - 1];
         return "<font color=\'" + _loc1_ + "\'>" + this.name + "</font>";
      }
   }
}

