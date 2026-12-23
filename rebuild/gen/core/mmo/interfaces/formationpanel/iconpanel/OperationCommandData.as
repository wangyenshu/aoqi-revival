// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.iconpanel
{
   import mmo.interfaces.formation.FormationPetInfo;
   
   public class OperationCommandData
   {
      
      private var _inputPetInfo:FormationPetInfo;
      
      private var _isClickInPackage:Boolean;
      
      public var petSeries:Array;
      
      public var petInfos:Array;
      
      public var formationShowIndexs:Array = [];
      
      public var packageShowIds:Array = [];
      
      public function OperationCommandData(param1:FormationPetInfo, param2:Boolean, param3:Array, param4:Array)
      {
         super();
         this._inputPetInfo = param1;
         this._isClickInPackage = param2;
         this.petInfos = param4;
         this.petSeries = param3;
      }
      
      public function get isClickInPackage() : Boolean
      {
         return this._isClickInPackage;
      }
      
      public function get inputPetInfo() : FormationPetInfo
      {
         return this._inputPetInfo;
      }
   }
}

