// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.multipleformpet
{
   import mmo.interfaces.IDownloadInitService;
   
   public interface IMultipleFormPetService extends IDownloadInitService
   {
      
      function getSwitchPetRaceIds(param1:int) : Array;
      
      function switchForm(param1:int, param2:int, param3:int = -1, param4:Function = null, param5:Function = null) : void;
      
      function customSwitchFormWithServer(param1:Object, param2:int = -1, param3:String = "", param4:Object = null, param5:Function = null, param6:Function = null) : void;
      
      function customSwitchForm(param1:Object, param2:int = -1, param3:Array = null, param4:Function = null, param5:Array = null) : Object;
   }
}

