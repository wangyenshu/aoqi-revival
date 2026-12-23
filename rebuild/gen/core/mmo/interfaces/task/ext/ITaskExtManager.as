// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.ext
{
   import mmo.interfaces.IInitService;
   import mmo.loader.loadingsprite.ILoadingSprite;
   
   public interface ITaskExtManager extends IInitService
   {
      
      function initTask(param1:ILoadingSprite) : void;
      
      function clearTask() : void;
      
      function hasAllTaskDownload() : Boolean;
   }
}

