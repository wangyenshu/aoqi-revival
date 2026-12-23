// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chat
{
   import com.fairygui.GComponent;
   import flash.display.DisplayObjectContainer;
   import flash.events.Event;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   
   public class ChatMaterialRenderBase implements IChatMaterialRender
   {
      
      protected var surface:GComponent;
      
      protected var active:Boolean = true;
      
      protected var disposed:Boolean;
      
      protected var scope:ChatMaterialRenderScope;
      
      private var _host:GComponent;
      
      private var _resize:Function;
      
      private var _playing:Boolean;
      
      private var _onReady:Function;
      
      private var _onError:Function;
      
      private var _settled:Boolean;
      
      public function ChatMaterialRenderBase(param1:Object, param2:Object, param3:Number, param4:Number, param5:Boolean = false)
      {
         var width:Number;
         var height:Number;
         var nativeHost:DisplayObjectContainer = null;
         var container:Object = param1;
         var options:Object = param2;
         var defaultWidth:Number = param3;
         var defaultHeight:Number = param4;
         var behind:Boolean = param5;
         this.scope = new ChatMaterialRenderScope();
         super();
         if(!(container is GComponent) && !(container is DisplayObjectContainer))
         {
            throw new ArgumentError("聊天物品渲染容器须为 GComponent 或 DisplayObjectContainer");
         }
         this.surface = new GComponent();
         this.surface.name = "chatMaterial";
         this.surface.touchable = false;
         this._host = container as GComponent;
         if(this._host != null)
         {
            if(behind)
            {
               this._host.addChildAt(this.surface,0);
            }
            else
            {
               this._host.addChild(this.surface);
            }
            this._resize = function():void
            {
               if(!disposed)
               {
                  setSize(_host.width,_host.height);
               }
            };
            this._host.addSizeChangeCallback(this._resize);
         }
         else
         {
            nativeHost = container as DisplayObjectContainer;
            if(behind)
            {
               nativeHost.addChildAt(this.surface.displayObject,0);
            }
            else
            {
               nativeHost.addChild(this.surface.displayObject);
            }
         }
         width = options != null && options.width != null ? Number(options.width) : (this._host == null ? defaultWidth : Number(this._host.width));
         height = options != null && options.height != null ? Number(options.height) : (this._host == null ? defaultHeight : Number(this._host.height));
         this.surface.setSize(isFinite(width) && width >= 0 ? width : defaultWidth,isFinite(height) && height >= 0 ? height : defaultHeight);
         this._playing = options == null || options.playing !== false;
         this.active = this._playing && this.surface.displayObject.stage != null;
         this._onReady = options == null ? null : options.onReady as Function;
         this._onError = options == null ? null : options.onError as Function;
         this.surface.displayObject.addEventListener(Event.ADDED_TO_STAGE,this.onStageChanged);
         this.surface.displayObject.addEventListener(Event.REMOVED_FROM_STAGE,this.onStageChanged);
      }
      
      public function setSize(param1:Number, param2:Number) : void
      {
         if(this.disposed || Boolean(this.surface.isDisposed) || !isFinite(param1) || !isFinite(param2))
         {
            return;
         }
         this.surface.setSize(Math.max(0,param1),Math.max(0,param2));
         this.layout();
      }
      
      public function setActive(param1:Boolean) : void
      {
         if(this.disposed)
         {
            return;
         }
         if(this.surface.isDisposed)
         {
            return;
         }
         this._playing = param1;
         this.active = this._playing && this.surface.displayObject.stage != null;
         this.updateAnimation();
      }
      
      private function onStageChanged(param1:Event) : void
      {
         if(this.disposed)
         {
            return;
         }
         this.active = this._playing && param1.type == Event.ADDED_TO_STAGE;
         this.updateAnimation();
      }
      
      protected function renderReady() : void
      {
         if(this.disposed || this._settled)
         {
            return;
         }
         this._settled = true;
         var _loc1_:Function = this._onReady;
         this._onReady = null;
         this._onError = null;
         if(_loc1_ != null)
         {
            try
            {
               _loc1_(this);
            }
            catch(ignored:Error)
            {
            }
         }
      }
      
      protected function renderFailed(param1:Error) : void
      {
         if(this.disposed || this._settled)
         {
            return;
         }
         this._settled = true;
         var _loc2_:Function = this._onError;
         this._onReady = null;
         this._onError = null;
         if(_loc2_ != null)
         {
            try
            {
               _loc2_(param1);
            }
            catch(ignored:Error)
            {
            }
         }
      }
      
      protected function layout() : void
      {
      }
      
      protected function updateAnimation() : void
      {
      }
      
      public function dispose() : void
      {
         if(this.disposed)
         {
            return;
         }
         this.disposed = true;
         if(this._host != null)
         {
            this._host.removeSizeChangeCallback(this._resize);
         }
         this._host = null;
         this._resize = null;
         this._onReady = null;
         this._onError = null;
         this.scope.dispose();
         if(!this.surface.isDisposed)
         {
            this.surface.displayObject.removeEventListener(Event.ADDED_TO_STAGE,this.onStageChanged);
            this.surface.displayObject.removeEventListener(Event.REMOVED_FROM_STAGE,this.onStageChanged);
            if(this.surface.parent == null && this.surface.displayObject.parent != null)
            {
               this.surface.displayObject.parent.removeChild(this.surface.displayObject);
            }
            this.surface.dispose();
         }
         this.surface = null;
      }
   }
}

