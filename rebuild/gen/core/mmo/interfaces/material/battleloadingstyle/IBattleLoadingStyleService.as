// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battleloadingstyle
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IBattleLoadingStyleService extends IMaterialService
   {
      
      function getAllStyle() : Array;
      
      function getStyle(param1:int) : BattleLoadingStyle;
      
      function showPanel() : void;
      
      function showInContainer(param1:Sprite) : void;
      
      function loadStyleRes(param1:Array, param2:Function, param3:ApplicationDomain) : void;
      
      function getDisplayPreference() : int;
      
      function setDisplayPreference(param1:int) : void;
      
      function setChooseStyle(param1:int) : void;
      
      function isStyleChosen(param1:int) : Boolean;
   }
}

