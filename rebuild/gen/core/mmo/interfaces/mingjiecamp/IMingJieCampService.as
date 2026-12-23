// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mingjiecamp
{
   import mmo.interfaces.IInitService;
   
   public interface IMingJieCampService extends IInitService
   {
      
      function get myCampId() : int;
      
      function showAwardPanel(param1:int, param2:Function, param3:Boolean = false) : void;
      
      function showAwardPanelByChangeSetId(param1:int, param2:Function, param3:Boolean = true) : void;
      
      function showMainPanel() : void;
   }
}

