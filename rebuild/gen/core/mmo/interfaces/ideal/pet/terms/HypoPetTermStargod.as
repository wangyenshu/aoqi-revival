// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet.terms
{
   import mmo.interfaces.ideal.pet.IdealPetEraTemplate;
   import mmo.interfaces.ideal.pet.classification.HypoTermArray;
   
   public class HypoPetTermStargod extends HypoTermArray
   {
      
      public static const DEFAULT_C_GOLD:int = 79;
      
      public static const DEFAULT_C_RED:int = 80;
      
      private var _termChangeable:HypoPetTermStargodChangeable = new HypoPetTermStargodChangeable();
      
      private var _maxLevel:int = 6;
      
      private var _hasChangeable:Boolean = true;
      
      public function HypoPetTermStargod()
      {
         super();
         this._termChangeable = new HypoPetTermStargodChangeable();
      }
      
      public function get termChangeable() : HypoPetTermStargodChangeable
      {
         return this._termChangeable;
      }
      
      public function get defineIds() : Array
      {
         return data;
      }
      
      public function getFullDefines() : Array
      {
         var _loc1_:Array = data;
         if(!this._termChangeable.isDefault())
         {
            _loc1_.push(this._termChangeable.defineId);
         }
         return _loc1_.concat();
      }
      
      public function setMaxLevel(param1:int) : void
      {
         this._maxLevel = param1;
      }
      
      public function setChangeable(param1:Boolean) : void
      {
         this._hasChangeable = param1;
      }
      
      public function get level() : int
      {
         return this._maxLevel;
      }
      
      override protected function setData(param1:String) : void
      {
         super.setData(param1);
         if(eraTemplate == IdealPetEraTemplate.STARGOD_REC_GOLD)
         {
            this._termChangeable.init(IdealPetEraTemplate.STARGOD_CHANGEABLE_GOLD,DEFAULT_C_GOLD.toString());
         }
         if(eraTemplate == IdealPetEraTemplate.STARGOD_REC_RED)
         {
            this._termChangeable.init(IdealPetEraTemplate.STARGOD_CHANGEABLE_RED,DEFAULT_C_RED.toString());
         }
      }
      
      override protected function convertArr(param1:String) : Array
      {
         return str2IntArray(param1,",");
      }
      
      public function toSeq() : String
      {
         var allStars:Array = this.defineIds.map(function(param1:int, ... rest):String
         {
            return formatSlot(param1);
         });
         if(this._hasChangeable)
         {
            allStars.push(this.formatSlot(this._termChangeable.defineId));
         }
         return allStars.join("#");
      }
      
      private function formatSlot(param1:int) : String
      {
         return param1 + ":" + this.level;
      }
      
      override public function fillObject(param1:Object) : void
      {
         param1["sgs"] = this.toSeq();
      }
   }
}

