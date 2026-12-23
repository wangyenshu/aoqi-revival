// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.rentpet.SystemRentPetType;
   
   public class FormationPanelParam
   {
      
      public var formationList:Array = null;
      
      public var petList:Object = null;
      
      public var currentFormationId:int = 1;
      
      public var borrowedPetList:Array = null;
      
      public var domain:ApplicationDomain = null;
      
      public var useDefaultRes:Boolean = true;
      
      public var lockWhenLoadRes:Boolean = true;
      
      public var extraSummone:Object = {};
      
      public var forbinUpPet:Array = null;
      
      public var forbinDownPet:Array = null;
      
      public var isShowBossPet:Boolean = true;
      
      public var isShowBorrowedPet:Boolean = true;
      
      public var borrowPetType:SystemRentPetType = SystemRentPetType.ALL;
      
      public var needHideCarriedPet:Boolean = false;
      
      public var switchExtraSummoneNeedCallCmd:Boolean = false;
      
      public function FormationPanelParam()
      {
         super();
      }
   }
}

