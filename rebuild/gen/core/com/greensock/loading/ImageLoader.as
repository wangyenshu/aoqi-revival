// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.greensock.loading
{
   import com.greensock.events.LoaderEvent;
   import com.greensock.loading.core.DisplayObjectLoader;
   import com.greensock.loading.core.LoaderItem;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.ProgressEvent;
   
   public class ImageLoader extends DisplayObjectLoader
   {
      
      private static var _classActivated:Boolean = _activateClass("ImageLoader",ImageLoader,"jpg,jpeg,png,gif,bmp");
      
      public function ImageLoader(param1:*, param2:Object = null)
      {
         super(param1,param2);
         _type = "ImageLoader";
      }
      
      override protected function _load() : void
      {
         var _loc1_:Array = null;
         var _loc2_:LoaderItem = null;
         var _loc3_:int = 0;
         if(this.vars.noCache != true)
         {
            _loc1_ = _globalRootLoader.getChildren(true,true);
            _loc3_ = int(_loc1_.length);
            while(--_loc3_ > -1)
            {
               _loc2_ = _loc1_[_loc3_];
               if(_loc2_.url == _url && _loc2_ != this && _loc2_.status == LoaderStatus.COMPLETED && _loc2_ is ImageLoader)
               {
                  _closeStream();
                  _content = new Bitmap(ImageLoader(_loc2_).rawContent.bitmapData,"auto",Boolean(this.vars.smoothing != false));
                  Object(_sprite).rawContent = _content as DisplayObject;
                  _initted = true;
                  _progressHandler(new ProgressEvent(ProgressEvent.PROGRESS,false,false,_loc2_.bytesLoaded,_loc2_.bytesTotal));
                  dispatchEvent(new LoaderEvent(LoaderEvent.INIT,this));
                  _completeHandler(null);
                  return;
               }
            }
         }
         super._load();
      }
      
      override protected function _initHandler(param1:Event) : void
      {
         _determineScriptAccess();
         if(!_scriptAccessDenied)
         {
            _content = Bitmap(_loader.content);
            _content.smoothing = Boolean(this.vars.smoothing != false);
         }
         else
         {
            _content = _loader;
         }
         super._initHandler(param1);
      }
   }
}

