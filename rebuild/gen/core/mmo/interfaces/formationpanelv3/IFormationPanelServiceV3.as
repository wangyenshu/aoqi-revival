// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3
{
   import com.fairygui.GComponent;
   import mmo.interfaces.IInitService;
   
   public interface IFormationPanelServiceV3 extends IInitService
   {
      
      function showPanel(param1:FormationPanelParamV3, param2:Function, param3:Function) : void;
      
      function renderPanelCustomRes(param1:FormationPanelParamV3, param2:Function, param3:GComponent) : void;
      
      function showSummonSelectPanel(param1:int) : void;
   }
}

