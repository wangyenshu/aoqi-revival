// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlebackground
{
   import flash.display.Sprite;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IBattleBackgroundService extends IMaterialService
   {
      
      function setChooseGround(param1:int) : void;
      
      function getDisplayPreference() : int;
      
      function setDisplayPreference(param1:int) : void;
      
      function getAllBackground() : Array;
      
      function showInContainer(param1:Sprite) : void;
      
      function isBgChoose(param1:int) : Boolean;
      
      function goGet(param1:int) : void;
      
      function hasBackgroundData(param1:String) : Boolean;
      
      function hasObtained(param1:int) : Boolean;
   }
}

