// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.buddomainitem
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class BudDomainItem extends Material
   {
      
      private var _useType:int;
      
      private var _effectType:int;
      
      private var _effectValue:int;
      
      public function BudDomainItem(param1:int, param2:String, param3:int, param4:int, param5:int, param6:String, param7:int, param8:int, param9:int)
      {
         this._useType = param7;
         this._effectType = param8;
         this._effectValue = param9;
         var _loc10_:Boolean = true;
         if(param4 == 0)
         {
            _loc10_ = false;
         }
         super(param1,MaterialTypes.BUDDOMAIN_ITEM,param2,vipLvlLimit,param4,false,param5,canSale,param3,param6);
      }
      
      public function get useType() : int
      {
         return this._useType;
      }
      
      public function get effectType() : int
      {
         return this._effectType;
      }
      
      public function get effectValue() : int
      {
         return this._effectValue;
      }
   }
}

