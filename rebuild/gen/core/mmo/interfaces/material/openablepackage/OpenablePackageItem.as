// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.openablepackage
{
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.MaterialTypes;
   
   public class OpenablePackageItem
   {
      
      private var _packageType:String;
      
      private var _rate:Number;
      
      private var _materialParams:String;
      
      public function OpenablePackageItem(param1:String)
      {
         super();
         this.biuldItem(param1);
      }
      
      private function biuldItem(param1:String) : void
      {
         this._rate = 0;
         var _loc2_:String = param1;
         if(param1.indexOf("%") > -1)
         {
            this._rate = parseFloat(param1.split("%")[1]);
            _loc2_ = param1.split("%")[0];
         }
         if(_loc2_.indexOf("PetSkin") > -1 || _loc2_.indexOf("PetGain") > -1)
         {
            this._packageType = _loc2_.split(":")[0];
            this._materialParams = "100:" + _loc2_.split(":")[1] + ":1";
         }
         else
         {
            this._packageType = "Material";
            this._materialParams = _loc2_;
         }
      }
      
      public function get isMaterial() : Boolean
      {
         return this._packageType == "Material";
      }
      
      public function get isPetGain() : Boolean
      {
         return this._packageType == "PetGain";
      }
      
      public function get isPetSkin() : Boolean
      {
         return this._packageType == "PetSkin";
      }
      
      public function get isOneLimitItem() : Boolean
      {
         if(this.isPetSkin || this.isPetGain)
         {
            return true;
         }
         switch(this.materialMCD.type)
         {
            case MaterialTypes.TYPE_PET:
            case MaterialTypes.CLOTHES:
            case MaterialTypes.USERCARD_SKIN:
            case MaterialTypes.BATTLE_LOADING_STYLE:
               return true;
            default:
               return false;
         }
      }
      
      public function get packageType() : String
      {
         return this._packageType;
      }
      
      public function get rate() : Number
      {
         return this._rate;
      }
      
      public function get materialParams() : String
      {
         return this._materialParams;
      }
      
      public function get materialMCD() : MaterialCommonData
      {
         return MaterialCommonData.create(this._materialParams);
      }
   }
}

