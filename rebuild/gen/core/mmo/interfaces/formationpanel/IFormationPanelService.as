// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel
{
   import mmo.interfaces.IInitService;
   
   public interface IFormationPanelService extends IInitService
   {
      
      function getDefaultFormationPanelRes(param1:IFormationPanelModel, param2:Function) : void;
      
      function getFormationPanelModel(param1:Array, param2:Object, param3:int = 1, param4:Array = null) : IFormationPanelModel;
      
      function getFormationBarView(param1:IFormationPanelModel, param2:Boolean = false) : FormationPanelView;
      
      function getFormationIconPanelView(param1:IFormationPanelModel) : FormationPanelView;
      
      function getFormationHeroBarView(param1:IFormationPanelModel) : FormationPanelView;
      
      function getFormationFightPowerView(param1:IFormationPanelModel) : FormationPanelView;
      
      function getFormationAttackOrder(param1:IFormationPanelModel) : FormationPanelView;
      
      function removePetFromFormationById(param1:int, param2:FormationPanelView) : void;
      
      function addPetToFormationById(param1:int, param2:int, param3:FormationPanelView) : void;
      
      function clearBackground(param1:FormationPanelView) : void;
      
      function setInputEnable(param1:Boolean, param2:FormationPanelView) : void;
      
      function freezeSummonPosition(param1:FormationPanelView) : void;
      
      function recoverSummonPosition(param1:FormationPanelView) : void;
      
      function freezePetById(param1:int, param2:FormationPanelView) : void;
      
      function recoverPetById(param1:int, param2:FormationPanelView) : void;
      
      function getIconPanelVersion() : int;
      
      function buildFormationListFromCacheObj(param1:Object) : Array;
      
      function getFormationPsychicsBarView(param1:IFormationPanelModel) : FormationPanelView;
   }
}

