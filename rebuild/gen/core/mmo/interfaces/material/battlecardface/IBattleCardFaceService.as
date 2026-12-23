// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.battlecardface
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   
   public interface IBattleCardFaceService extends IMaterialService
   {
      
      function getAllCardFace() : Array;
      
      function showInContainer(param1:Sprite) : void;
      
      function setChooseCardFace(param1:int) : void;
      
      function isCardFaceChosen(param1:int) : Boolean;
      
      function loadCardFaceRes(param1:int, param2:Object, param3:Function, param4:ApplicationDomain) : void;
      
      function getCardFaceData(param1:int) : Object;
      
      function hasObtained(param1:int) : Boolean;
   }
}

