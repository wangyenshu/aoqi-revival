// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gameking
{
   import flash.display.InteractiveObject;
   import mmo.interfaces.IDownloadInitService;
   
   public interface IGameKingService extends IDownloadInitService
   {
      
      function showGameKingPanel() : *;
      
      function showEtConfirmPanel(param1:String, param2:Function = null) : *;
      
      function regGameEt(param1:String, param2:InteractiveObject, param3:Function = null, param4:Boolean = true, param5:int = -1) : *;
   }
}

