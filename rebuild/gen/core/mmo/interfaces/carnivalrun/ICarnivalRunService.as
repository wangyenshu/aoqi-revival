// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.carnivalrun
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface ICarnivalRunService extends IInitService
   {
      
      function getCarnivalRunActInfoById(param1:int) : CarnivalRunActInfo;
      
      function isThisActRunningNow(param1:int) : Boolean;
      
      function getCarnivalRunNoticeIcon(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:Function = null) : Sprite;
   }
}

