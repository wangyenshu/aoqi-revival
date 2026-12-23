// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import mmo.region.Translator;
   
   public class FormationDefine
   {
      
      public var id:int;
      
      public var name:String;
      
      public var data:Array;
      
      private var _attribute:String;
      
      private var _normalPetLimit:int;
      
      private var _summoneeOccupied:Boolean;
      
      public function FormationDefine(param1:int, param2:String, param3:Array, param4:String, param5:int = 0, param6:Boolean = false)
      {
         super();
         this.id = param1;
         this.name = Translator.translate(param2);
         this.data = param3;
         this._attribute = param4;
         this._normalPetLimit = param5 == 0 ? int(this.data.length) : param5;
         this._summoneeOccupied = param6;
      }
      
      public function get attribute() : String
      {
         return this._attribute;
      }
      
      public function get advancedAttribute() : String
      {
         return this.attribute;
      }
      
      public function isOnFormation(param1:int) : Boolean
      {
         return !FormationPos.DISABLE_POS.match(this.data.indexOf(param1));
      }
      
      public function getPos(param1:int) : FormationPos
      {
         return this.isOnFormation(param1) ? FormationPos.ENABLE_POS : FormationPos.DISABLE_POS;
      }
      
      public function getEmptyPs() : String
      {
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < FormationImageConfig.FORMATION_IMAGE_NUM)
         {
            if(this.data.indexOf(_loc2_) < 0)
            {
               _loc1_.push(FormationPos.DISABLE_POS.pos);
            }
            else
            {
               _loc1_.push(FormationPos.ENABLE_POS.pos);
            }
            _loc2_++;
         }
         return _loc1_.join("#");
      }
      
      public function get normalPetLimit() : int
      {
         return this._normalPetLimit;
      }
      
      public function get summoneeOccupied() : Boolean
      {
         return this._summoneeOccupied;
      }
      
      public function get level() : int
      {
         return 10;
      }
      
      public function get levelUpMoney() : int
      {
         return 0;
      }
      
      public function get upgradeMoney() : int
      {
         return 0;
      }
   }
}

