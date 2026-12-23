// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petfb
{
   import mmo.interfaces.IInitService;
   
   public interface IPetFbService extends IInitService
   {
      
      function initListeners() : void;
      
      function showFBMainPanel(param1:String = null) : void;
      
      function get fbSceneWidth() : int;
      
      function get fbSceneHeight() : int;
      
      function addCommand(param1:*, param2:String, param3:int) : void;
      
      function joinTreasure(param1:String, param2:String) : void;
      
      function showTreasureNote() : void;
      
      function startFB(param1:String, param2:int, param3:int, param4:IFBPetHelper = null) : void;
      
      function leaveFB() : void;
      
      function newPetAndSetPlayLocation() : void;
      
      function showHuanGuangFbMainPanel() : void;
      
      function showMergeGuardStonePanel() : void;
   }
}

