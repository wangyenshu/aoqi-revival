// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import mmo.interfaces.IService;
   
   public interface IMaterialGetPanel extends IService
   {
      
      function showPanel(param1:int, param2:int, param3:int, param4:Function = null) : void;
      
      function showTips(param1:int, param2:int, param3:int, param4:Function = null) : void;
      
      function showPanelWithArray(param1:Array, param2:Function = null, param3:Boolean = true) : void;
      
      function showPanelWithChangeSet(param1:int, param2:Function = null, param3:Boolean = true, param4:Boolean = true) : void;
      
      function showFailMsg(param1:int, param2:Function = null) : void;
      
      function showFailMsgWithArray(param1:Array, param2:Function = null) : void;
   }
}

