// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pettitle
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IDownloadInitService;
   
   public interface IPetTitleService extends IDownloadInitService
   {
      
      function showMainPanel() : void;
      
      function showCollectionPanel(param1:int = 0) : void;
      
      function getTitleMovie(param1:int, param2:Number = 0, param3:Number = 0, param4:ApplicationDomain = null, param5:Function = null) : Sprite;
      
      function playTitleBattleDemo(param1:int, param2:Function = null) : void;
   }
}

