// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.weekly
{
   import flash.display.MovieClip;
   import mmo.interfaces.IDownloadInitService;
   
   public interface IWeeklyService extends IDownloadInitService
   {
      
      function showLastestWeekly(param1:MovieClip = null, param2:int = -1) : void;
      
      function addIcon() : void;
      
      function showWeeklyAt(param1:String, param2:int = 0) : void;
   }
}

