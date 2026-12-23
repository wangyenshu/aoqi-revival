// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.proficient
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IProficientService extends IInitService
   {
      
      function showMainPanel() : void;
      
      function showAllProficient() : void;
      
      function showSelectProficient(param1:int, param2:int, param3:int, param4:int, param5:Function = null) : void;
      
      function showActivatePanel(param1:int, param2:int) : void;
      
      function showUpgradePanel(param1:int, param2:int, param3:int) : void;
      
      function showProficientInroduce(param1:ProficientInfo) : void;
      
      function showGetItemPanel() : void;
      
      function showNewProficient() : void;
      
      function getProficientIcon(param1:int, param2:int, param3:int, param4:Boolean = true) : Sprite;
      
      function getProficientInfo(param1:int) : ProficientInfo;
      
      function getProficientTips(param1:int, param2:int) : String;
      
      function isOpenProficient(param1:int, param2:int) : Boolean;
   }
}

