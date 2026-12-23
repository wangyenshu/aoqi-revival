// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.goldperfectpet
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   
   public interface IGoldPerfectPetService extends IInitService
   {
      
      function showGoldPerfectPetPanelByConfig(param1:int) : void;
      
      function showCheckAllGoldPerfectPetPanel() : void;
      
      function getInfoByConfigId(param1:int) : GoldPerfectInfo;
      
      function showFreePerfectPanel(param1:int, param2:int, param3:int = 0) : void;
      
      function showSpecialPerfectMainPanel(param1:int = 0, param2:Array = null, param3:Array = null) : void;
      
      function isPetAlmostPerfect(param1:int) : Boolean;
      
      function isEquipmentOverflow(param1:PetBriefInfo) : Boolean;
      
      function isStarGodOverflow(param1:PetBriefInfo) : Boolean;
      
      function showPanelByGoldPerfectConfig(param1:GoldPerfectInfo, param2:int = 3, param3:Boolean = true) : void;
   }
}

