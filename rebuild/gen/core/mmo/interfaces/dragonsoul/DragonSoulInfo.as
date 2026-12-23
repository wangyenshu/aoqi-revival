// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragonsoul
{
   import flash.utils.getDefinitionByName;
   import mmo.region.Translator;
   
   public class DragonSoulInfo
   {
      
      private var _id:int = 0;
      
      private var _name:String = "";
      
      private var _attributeName:Array = [];
      
      private var _maxLevel:int = 0;
      
      private var _improvementPerLv:Array = [];
      
      private var _improvementType:Array = [];
      
      public function DragonSoulInfo(param1:int, param2:String, param3:Array, param4:int, param5:Array, param6:Array = null)
      {
         var _loc7_:int = 0;
         super();
         this._id = param1;
         this._name = param2;
         this._attributeName = param3;
         this._maxLevel = param4;
         this._improvementPerLv = param5;
         if(param6 == null)
         {
            _loc7_ = 0;
            while(_loc7_ < param3.length)
            {
               this._improvementType[_loc7_] = DragonSoulImprovementType.PERCENT;
               _loc7_++;
            }
         }
         else
         {
            this._improvementType = param6;
         }
      }
      
      public static function parseObj(param1:*) : DragonSoulInfo
      {
         return new DragonSoulInfo(param1["id"],param1["name"],param1["attrName"],param1["maxLevel"],param1["improvement"],param1["improvementType"]);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get attributeName() : Array
      {
         return Translator.translateArray(this._attributeName);
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
      }
      
      public function get improvementPerLv() : Array
      {
         return this._improvementPerLv;
      }
      
      public function get improvementType() : Array
      {
         return this._improvementType;
      }
   }
}

