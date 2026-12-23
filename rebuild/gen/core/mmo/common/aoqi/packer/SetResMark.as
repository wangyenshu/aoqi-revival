// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   import mmo.loader.LoaderContainer;
   
   public class SetResMark
   {
      
      public function SetResMark()
      {
         super();
      }
      
      private function get isSetMarkAvailable() : Boolean
      {
         var _loc1_:* = LocalStore.getValue("extmonitor-setresmark",UserInfo.userName);
         return _loc1_ == null || Boolean(_loc1_);
      }
      
      public function mark(param1:*) : void
      {
         var targetDisplayObj:DisplayObject = null;
         var isVisible:Boolean = false;
         var tp:DisplayObjectContainer = null;
         var rect:Rectangle = null;
         var redRect:Sprite = null;
         var tId:* = undefined;
         var onRemoveFromStage:Function = null;
         var target:* = param1;
         if(Boolean(target) && Boolean(ConfigReader.instance.debug) && this.isSetMarkAvailable)
         {
            if(target is DisplayObject)
            {
               targetDisplayObj = target;
            }
            else if(target is GObject)
            {
               targetDisplayObj = GObject(target).displayObject;
            }
            if(Boolean(targetDisplayObj))
            {
               isVisible = targetDisplayObj.visible;
               tp = targetDisplayObj.parent;
               while(tp != null)
               {
                  isVisible &&= tp.visible;
                  tp = tp.parent;
               }
               if(isVisible)
               {
                  onRemoveFromStage = function(param1:Event):*
                  {
                     targetDisplayObj.removeEventListener(Event.REMOVED_FROM_STAGE,onRemoveFromStage);
                     clearTimeout(tId);
                     if(redRect.parent != null)
                     {
                        LoaderContainer.instance.stage.removeChild(redRect);
                     }
                  };
                  rect = DisplayObject(targetDisplayObj).getRect(LoaderContainer.instance.stage);
                  redRect = new Sprite();
                  redRect.graphics.lineStyle(1,16711680,1);
                  redRect.graphics.drawRect(0,0,rect.width,rect.height);
                  redRect.x = rect.x;
                  redRect.y = rect.y;
                  LoaderContainer.instance.stage.addChild(redRect);
                  tId = setTimeout(function():*
                  {
                     targetDisplayObj.removeEventListener(Event.REMOVED_FROM_STAGE,onRemoveFromStage);
                     clearTimeout(tId);
                     if(redRect.parent != null)
                     {
                        LoaderContainer.instance.stage.removeChild(redRect);
                     }
                  },2000);
                  targetDisplayObj.addEventListener(Event.REMOVED_FROM_STAGE,onRemoveFromStage);
               }
            }
         }
      }
   }
}

