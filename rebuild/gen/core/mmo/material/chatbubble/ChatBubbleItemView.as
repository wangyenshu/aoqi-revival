// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import mmo.common.Loading;
   import mmo.common.utils.dt.easyview.BitmapMovieClip;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   import mmo.interfaces.material.chatbubble.IChatBubbleService;
   
   internal final class ChatBubbleItemView extends MaterialViewContainer implements IDispose
   {
      
      private var _bubbleId:int;
      
      private var _service:IChatBubbleService;
      
      private var _domain:ApplicationDomain;
      
      private var _preview:Sprite;
      
      private var _render:IChatMaterialRender;
      
      private var _bitmap:Bitmap;
      
      private var _loading:BitmapMovieClip;
      
      private var _targetWidth:int;
      
      private var _targetHeight:int;
      
      private var _callback:Function;
      
      private var _thisObject:*;
      
      private var _started:Boolean;
      
      private var _settled:Boolean;
      
      private var _disposed:Boolean;
      
      public function ChatBubbleItemView(param1:int, param2:IChatBubbleService, param3:ApplicationDomain, param4:int, param5:int, param6:Boolean, param7:Function, param8:*)
      {
         super(param1,"flash.display.Sprite","",null,null,param4,param5,false,param3);
         this._bubbleId = param1;
         this._service = param2;
         this._domain = param3;
         this._targetWidth = param4 > 0 ? param4 : (param5 > 0 ? param5 : 60);
         this._targetHeight = param5 > 0 ? param5 : (param4 > 0 ? param4 : 60);
         this._callback = param7;
         this._thisObject = param8;
         mouseEnabled = false;
         mouseChildren = false;
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,this._targetWidth,this._targetHeight);
         graphics.endFill();
         if(param6)
         {
            this.startLoad();
         }
      }
      
      override public function startLoad() : void
      {
         if(this._started || this._disposed)
         {
            return;
         }
         this._started = true;
         Loading.prepareViewLoaderWaitingMovie(this.loadPreview);
      }
      
      private function loadPreview() : void
      {
         var loadingBounds:Rectangle;
         var loadingScale:Number = NaN;
         var render:IChatMaterialRender = null;
         if(this._disposed)
         {
            return;
         }
         this._loading = Loading.createViewLoaderWaitingMovie() as BitmapMovieClip;
         this._loading.name = "loading";
         this._loading.gotoAndStop(1);
         loadingBounds = this._loading.getBounds(this._loading);
         if(loadingBounds.width > 0 && loadingBounds.height > 0)
         {
            loadingScale = Math.min(1,this._targetWidth / loadingBounds.width,this._targetHeight / loadingBounds.height);
            this._loading.scaleX = this._loading.scaleY = loadingScale;
            this._loading.x = (this._targetWidth - loadingBounds.width * loadingScale) / 2 - loadingBounds.x * loadingScale;
            this._loading.y = (this._targetHeight - loadingBounds.height * loadingScale) / 2 - loadingBounds.y * loadingScale;
         }
         addChild(this._loading);
         this._preview = new Sprite();
         try
         {
            render = this._service.renderBubble(this._preview,this._bubbleId,this._domain,{
               "width":120,
               "height":50,
               "icon":true,
               "playing":false,
               "onReady":this.onReady,
               "onError":this.onError
            });
            if(this._settled || this._disposed)
            {
               render.dispose();
            }
            else
            {
               this._render = render;
            }
         }
         catch(error:Error)
         {
            complete(false);
         }
      }
      
      private function onReady(param1:IChatMaterialRender) : void
      {
         if(this._disposed)
         {
            return;
         }
         this._render = param1;
         this.complete(true);
      }
      
      private function onError(param1:Error) : void
      {
         this.complete(false);
      }
      
      private function complete(param1:Boolean) : void
      {
         var callback:Function;
         var thisObject:*;
         var pixels:BitmapData = null;
         var bounds:Rectangle = null;
         var scale:Number = NaN;
         var matrix:Matrix = null;
         var success:Boolean = param1;
         if(this._settled || this._disposed)
         {
            return;
         }
         this._settled = true;
         if(success)
         {
            try
            {
               bounds = this._preview.getBounds(this._preview);
               if(bounds.width > 0 && bounds.height > 0)
               {
                  scale = Math.min(this._targetWidth / bounds.width,this._targetHeight / bounds.height);
                  matrix = new Matrix(scale,0,0,scale,(this._targetWidth - bounds.width * scale) / 2 - bounds.x * scale,(this._targetHeight - bounds.height * scale) / 2 - bounds.y * scale);
                  pixels = new BitmapData(this._targetWidth,this._targetHeight,true,0);
                  pixels.draw(this._preview,matrix,null,null,null,true);
                  this._bitmap = new Bitmap(pixels,"auto",true);
                  this._bitmap.name = "view";
                  addChild(this._bitmap);
               }
            }
            catch(error:Error)
            {
               if(pixels != null)
               {
                  pixels.dispose();
               }
            }
         }
         if(this._bitmap != null)
         {
            this.clearLoading();
         }
         this.releasePreview();
         callback = this._callback;
         thisObject = this._thisObject;
         this._callback = null;
         this._thisObject = null;
         if(callback != null)
         {
            callback.apply(thisObject,[this]);
         }
      }
      
      private function clearLoading() : void
      {
         if(this._loading == null)
         {
            return;
         }
         this._loading.dispose();
         if(this._loading.parent != null)
         {
            this._loading.parent.removeChild(this._loading);
         }
         this._loading = null;
      }
      
      private function releasePreview() : void
      {
         if(this._render != null)
         {
            this._render.dispose();
         }
         this._render = null;
         this._preview = null;
         this._service = null;
         this._domain = null;
      }
      
      public function dispose() : void
      {
         if(this._disposed)
         {
            return;
         }
         this._disposed = true;
         this._callback = null;
         this._thisObject = null;
         this.releasePreview();
         this.clearLoading();
         if(this._bitmap != null && this._bitmap.bitmapData != null)
         {
            this._bitmap.bitmapData.dispose();
            this._bitmap.bitmapData = null;
         }
         this._bitmap = null;
      }
   }
}

