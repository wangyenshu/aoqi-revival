// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatemoji
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import flash.utils.Timer;
   import mmo.interfaces.material.chatemoji.ChatEmoji;
   import mmo.material.chat.ChatMaterialAnimation;
   import mmo.material.chat.ChatMaterialAssetLoader;
   import mmo.material.chat.ChatMaterialRenderBase;
   
   internal final class ChatEmojiRender extends ChatMaterialRenderBase
   {
      
      private var _holder:Sprite;
      
      private var _view:DisplayObject;
      
      private var _naturalSize:Boolean;
      
      private var _naturalBounds:Rectangle;
      
      private var _onNaturalSize:Function;
      
      private var _reportedWidth:Number = 0;
      
      private var _reportedHeight:Number = 0;
      
      public function ChatEmojiRender(param1:Object, param2:ChatEmoji, param3:ApplicationDomain, param4:Object)
      {
         var shell:GObject;
         var icon:Boolean;
         var detach:Function;
         var fail:Function;
         var path:String = null;
         var className:String = null;
         var parentDomain:ApplicationDomain = null;
         var loader:Loader = null;
         var timer:Timer = null;
         var settled:Boolean = false;
         var complete:Function = null;
         var failed:Function = null;
         var timeout:Function = null;
         var cached:Class = null;
         var container:Object = param1;
         var definition:ChatEmoji = param2;
         var domain:ApplicationDomain = param3;
         var options:Object = param4;
         this._holder = new Sprite();
         super(container,options,60,60);
         this._holder.mouseEnabled = false;
         this._holder.mouseChildren = false;
         shell = new GObject(this._holder);
         shell.touchable = false;
         surface.addChild(shell);
         if(definition == null)
         {
            renderFailed(new Error("聊天表情尚无正式定义"));
            return;
         }
         icon = options != null && Boolean(options.icon);
         this._naturalSize = !icon && options != null && options.naturalSize === true;
         this._onNaturalSize = this._naturalSize ? options.onNaturalSize as Function : null;
         path = "faceview/view" + definition.id + ".swf";
         className = "mmo.faceservice.face" + definition.id;
         parentDomain = domain == null ? ApplicationDomain.currentDomain : domain;
         if(parentDomain.hasDefinition(className))
         {
            try
            {
               cached = parentDomain.getDefinition(className) as Class;
               this.attach(new cached() as DisplayObject);
               renderReady();
               return;
            }
            catch(ignoredCache:Error)
            {
            }
         }
         loader = new Loader();
         timer = new Timer(12000,1);
         detach = function():void
         {
            timer.stop();
            timer.removeEventListener(TimerEvent.TIMER_COMPLETE,timeout);
            loader.contentLoaderInfo.removeEventListener(Event.COMPLETE,complete);
            loader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR,failed);
            loader.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,failed);
         };
         fail = function(param1:Error):void
         {
            if(settled)
            {
               return;
            }
            settled = true;
            detach();
            try
            {
               loader.close();
            }
            catch(ignoredClose:Error)
            {
            }
            try
            {
               loader.unloadAndStop(true);
            }
            catch(ignoredUnload:Error)
            {
            }
            renderFailed(param1);
         };
         complete = function(param1:Event):void
         {
            var loadedDomain:ApplicationDomain = null;
            var exported:Class = null;
            var event:Event = param1;
            if(disposed || settled)
            {
               return;
            }
            try
            {
               loadedDomain = loader.contentLoaderInfo.applicationDomain;
               exported = loadedDomain.getDefinition(className) as Class;
               attach(new exported() as DisplayObject);
               settled = true;
               detach();
               renderReady();
            }
            catch(error:Error)
            {
               fail(error);
            }
         };
         failed = function(param1:Event):void
         {
            fail(new Error("聊天表情类库加载失败：" + path));
         };
         timeout = function(param1:TimerEvent):void
         {
            fail(new Error("聊天表情类库加载超时：" + path));
         };
         scope.add(function():void
         {
            settled = true;
            detach();
            try
            {
               loader.close();
            }
            catch(ignoredClose:Error)
            {
            }
            try
            {
               loader.unloadAndStop(true);
            }
            catch(ignoredUnload:Error)
            {
            }
         });
         scope.add(ChatMaterialAssetLoader.load(path,function(param1:ByteArray):void
         {
            if(disposed)
            {
               return;
            }
            loader.contentLoaderInfo.addEventListener(Event.COMPLETE,complete);
            loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,failed);
            loader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR,failed);
            timer.addEventListener(TimerEvent.TIMER_COMPLETE,timeout);
            timer.start();
            var _loc2_:* = new LoaderContext(false,new ApplicationDomain(parentDomain));
            if("allowCodeImport" in _loc2_)
            {
               Object(_loc2_)["allowCodeImport"] = true;
            }
            else if("allowLoadBytesCodeExecution" in _loc2_)
            {
               Object(_loc2_)["allowLoadBytesCodeExecution"] = true;
            }
            loader.loadBytes(param1,_loc2_);
         },function(param1:Error):void
         {
            fail(param1);
         },options == null ? null : options.resourceRequest as Function));
      }
      
      private function attach(param1:DisplayObject) : void
      {
         if(param1 == null)
         {
            throw new Error("聊天表情导出类型不是 DisplayObject");
         }
         if(param1 is MovieClip)
         {
            MovieClip(param1).gotoAndStop(1);
         }
         this._view = param1;
         this._holder.addChild(this._view);
         this.layout();
         this.updateAnimation();
      }
      
      private function onFrame(param1:Event) : void
      {
         this.layout();
      }
      
      override protected function layout() : void
      {
         var _loc3_:Rectangle = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         if(this._view == null)
         {
            return;
         }
         var _loc1_:Rectangle = this._view.getBounds(this._view);
         if(_loc1_.width <= 0 || _loc1_.height <= 0)
         {
            return;
         }
         if(this._naturalSize)
         {
            _loc3_ = new Rectangle(Math.floor(_loc1_.left),Math.floor(_loc1_.top),Math.ceil(_loc1_.right) - Math.floor(_loc1_.left),Math.ceil(_loc1_.bottom) - Math.floor(_loc1_.top));
            this._naturalBounds = this._naturalBounds == null ? _loc3_ : this._naturalBounds.union(_loc3_);
            this._view.scaleX = this._view.scaleY = 1;
            this._view.x = -this._naturalBounds.x;
            this._view.y = -this._naturalBounds.y;
            _loc4_ = this._naturalBounds.width;
            _loc5_ = this._naturalBounds.height;
            surface.setSize(_loc4_,_loc5_);
            if(_loc4_ != this._reportedWidth || _loc5_ != this._reportedHeight)
            {
               this._reportedWidth = _loc4_;
               this._reportedHeight = _loc5_;
               if(this._onNaturalSize != null)
               {
                  this._onNaturalSize(_loc4_,_loc5_);
               }
            }
            return;
         }
         var _loc2_:Number = Math.min(surface.width / _loc1_.width,surface.height / _loc1_.height);
         this._view.scaleX = this._view.scaleY = _loc2_;
         this._view.x = (surface.width - _loc1_.width * _loc2_) / 2 - _loc1_.x * _loc2_;
         this._view.y = (surface.height - _loc1_.height * _loc2_) / 2 - _loc1_.y * _loc2_;
      }
      
      override protected function updateAnimation() : void
      {
         if(this._view == null)
         {
            return;
         }
         this._holder.removeEventListener(Event.ENTER_FRAME,this.onFrame);
         if(active)
         {
            this._holder.addEventListener(Event.ENTER_FRAME,this.onFrame);
         }
         ChatMaterialAnimation.setNativeActive(this._view,active);
         this.layout();
      }
      
      override public function dispose() : void
      {
         if(disposed)
         {
            return;
         }
         this._holder.removeEventListener(Event.ENTER_FRAME,this.onFrame);
         if(this._view != null)
         {
            ChatMaterialAnimation.setNativeActive(this._view,false);
            if(this._view.parent == this._holder)
            {
               this._holder.removeChild(this._view);
            }
            this._view = null;
         }
         this._onNaturalSize = null;
         this._naturalBounds = null;
         super.dispose();
         this._holder = null;
      }
   }
}

