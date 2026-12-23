// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.iconpanel
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   
   public interface IFormationIconPanelView
   {
      
      function init(param1:FormationPanelInfo = null) : void;
      
      function get heroSkillContainer() : Sprite;
      
      function getFormationImage() : Sprite;
      
      function getIconPanel() : Sprite;
      
      function setFormationVisible(param1:Boolean) : void;
      
      function setFormationSummonedById(param1:int) : void;
      
      function setFormationSummonedLocal(param1:int) : void;
      
      function getPsArray() : Array;
      
      function setPetIconLocation(param1:Vector.<Point>) : void;
      
      function freezePetId(param1:int) : void;
      
      function recoverPetId(param1:int) : void;
      
      function freezeSummonPosition() : void;
      
      function recoverSummonPosition() : void;
      
      function setInputEnable(param1:Boolean) : void;
      
      function clearBackground() : void;
      
      function addPetToFormationById(param1:int, param2:int) : void;
      
      function removeFromFormationByPetId(param1:int) : void;
   }
}

