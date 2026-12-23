// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petexppool.controller
{
   public class PEPModel
   {
      
      private static var instance:PEPModel;
      
      private var _exp:Number;
      
      private var _dayExp:Number;
      
      public function PEPModel()
      {
         super();
      }
      
      public static function getInstance() : PEPModel
      {
         if(instance == null)
         {
            instance = new PEPModel();
         }
         return instance;
      }
      
      public function parseInfo(param1:Object) : void
      {
         this._exp = param1["exp"];
         this._dayExp = param1["dge"];
      }
      
      public function handleSwitch(param1:Object) : void
      {
         this._exp += param1["ge"];
         this._dayExp += param1["ge"];
      }
      
      public function handleUseExp(param1:Object) : void
      {
         this._exp -= param1["de"];
      }
      
      public function get exp() : Number
      {
         return this._exp;
      }
   }
}

