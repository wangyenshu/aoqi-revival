// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3
{
   import mmo.interfaces.formationpanelv3.extra.FormationPanelExtraMultiForm;
   import mmo.interfaces.formationpanelv3.extra.FormationPanelExtraSummon;
   import mmo.interfaces.rentpet.SystemRentPetType;
   import mmo.loader.CompactDomain;
   
   public class FormationPanelParamV3
   {
      
      public var domain:CompactDomain = null;
      
      public var formationList:Array = null;
      
      public var linkingMode:Boolean = false;
      
      public var petList:Function = null;
      
      public var petSourcePlayer:Boolean = true;
      
      public var petSourceVirtual:Boolean = true;
      
      public var currentFormationId:int = -1;
      
      public var currentFormationPlanId:int = 0;
      
      public var forbidUpPet:Array = null;
      
      public var forbidDownPet:Array = null;
      
      public var forbinDownPs:Array = null;
      
      public var banDownPetIds:Array = null;
      
      public var isShowBorrowedPet:Boolean = false;
      
      public var initialBorrowedPet:Boolean = false;
      
      public var borrowPetType:SystemRentPetType = SystemRentPetType.ALL;
      
      public var packageIconCustomUpdateHandler:Function = null;
      
      public var formationIconCustomUpdateHandler:Function = null;
      
      public var extraSummon:FormationPanelExtraSummon = FormationPanelExtraSummon.createEmpty();
      
      public var isShowSummonedPet:Boolean = false;
      
      public var extraMultiForm:FormationPanelExtraMultiForm = FormationPanelExtraMultiForm.createEmpty();
      
      public var warehouseVipExclusive:Boolean = true;
      
      public var callbackBeforeDispose:Function = null;
      
      public var callbackFormationPetNotEnough:Function = null;
      
      public var usingSystemFormations:Boolean = false;
      
      public var system_addYearPayGuide:Boolean = false;
      
      public var system_addNomalGuide:Boolean = false;
      
      public var showing_ride:Boolean = false;
      
      public var isShowSearchFilter:Boolean = true;
      
      public var isShowBottomActions:Boolean = true;
      
      public var mode_petUseTrial:Boolean = false;
      
      public var extHandler:Function = null;
      
      public var isCustomRes:Boolean = false;
      
      public var isBountyPK:Boolean = false;
      
      public function FormationPanelParamV3()
      {
         super();
      }
   }
}

