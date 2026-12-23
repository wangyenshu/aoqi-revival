// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import mmo.common.DisplayUtil;
   import mmo.common.Loading;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.dt.easyview.BitmapMovieClip;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   import mmo.interfaces.material.chatbubble.ChatBubble;
   import mmo.interfaces.material.chatbubble.IChatBubbleService;
   import mmo.interfaces.tips.ITips;
   
   public class ChatBubbleTipsView extends Sprite implements ITips
   {
      
      private static const PREVIEW_WIDTH:Number = 200;
      
      private static const PREVIEW_HEIGHT:Number = 100;
      
      private static const BUBBLE_WIDTH:Number = 200;
      
      private static const BUBBLE_HEIGHT:Number = 45;
      
      private var _res:Sprite;
      
      private var _preview:Sprite;
      
      private var _text:TextField;
      
      private var _bubbleId:int;
      
      private var _render:IChatMaterialRender;
      
      private var _loading:BitmapMovieClip;
      
      private var _generation:uint;
      
      private var _ready:Boolean;
      
      public function ChatBubbleTipsView()
      {
         super();
         mouseEnabled = false;
         mouseChildren = false;
         addEventListener(Event.ADDED_TO_STAGE,this.onAdded);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         this.clearRender();
         if(this._res != null && this._res.parent == this)
         {
            removeChild(this._res);
         }
         this._res = param2;
         this._preview = null;
         this._text = null;
         this._bubbleId = param1 == null ? 0 : int(param1["id"]);
         if(this._res == null)
         {
            return;
         }
         addChild(this._res);
         var _loc3_:Sprite = this._res["container"] as Sprite;
         if(_loc3_ == null)
         {
            return;
         }
         DisplayUtil.clearContainer(_loc3_);
         var _loc4_:IChatBubbleService = ServiceContainer.getService(IChatBubbleService);
         var _loc5_:ChatBubble = _loc4_ == null ? null : _loc4_.getBubbleById(this._bubbleId);
         if(this._res["txtName"] != null)
         {
            this._res["txtName"].visible = false;
         }
         if(this._bubbleId <= 0)
         {
            return;
         }
         this._preview = new Sprite();
         this._preview.mouseEnabled = false;
         this._preview.mouseChildren = false;
         _loc3_.addChild(this._preview);
         var _loc6_:TextField = new TextField();
         _loc6_.mouseEnabled = false;
         _loc6_.selectable = false;
         _loc6_.width = BUBBLE_WIDTH;
         _loc6_.height = BUBBLE_HEIGHT;
         _loc6_.defaultTextFormat = new TextFormat("SimSun",14,_loc5_ == null || _loc5_.fontColor == "" ? 4473924 : uint(parseInt(_loc5_.fontColor,16)),false,false,false,null,null,TextFormatAlign.CENTER);
         ActUtil.setText(_loc6_,_loc5_ == null ? "聊天框" : _loc5_.name);
         _loc6_.height = _loc6_.textHeight + 4;
         this._text = _loc6_;
         _loc3_.addChild(_loc6_);
         this._preview.visible = false;
         this._text.visible = false;
         if(stage != null)
         {
            this.startRender();
         }
      }
      
      private function onAdded(param1:Event) : void
      {
         this.startRender();
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.clearRender();
      }
      
      private function startRender() : void
      {
         var service:IChatBubbleService;
         var generation:uint = 0;
         if(this._preview == null || this._render != null || this._bubbleId <= 0 || stage == null)
         {
            return;
         }
         generation = ++this._generation;
         this._ready = false;
         this._preview.visible = false;
         this._text.visible = false;
         this.showLoading(generation);
         service = ServiceContainer.getService(IChatBubbleService);
         if(service == null)
         {
            return;
         }
         try
         {
            this._render = service.renderBubble(this._preview,this._bubbleId,null,{
               "width":BUBBLE_WIDTH,
               "height":BUBBLE_HEIGHT,
               "icon":true,
               "onReady":function(param1:Object = null):void
               {
                  if(generation == _generation && stage != null)
                  {
                     layoutPreview();
                  }
               }
            });
         }
         catch(ignored:Error)
         {
         }
      }
      
      private function showLoading(param1:uint) : void
      {
         var generation:uint = param1;
         Loading.prepareViewLoaderWaitingMovie(function():void
         {
            if(generation != _generation || _ready || stage == null || _preview == null || _preview.parent == null || _loading != null)
            {
               return;
            }
            _loading = Loading.createViewLoaderWaitingMovie() as BitmapMovieClip;
            if(_loading == null)
            {
               return;
            }
            _loading.mouseEnabled = false;
            _loading.mouseChildren = false;
            _loading.gotoAndStop(1);
            _loading.play();
            _preview.parent.addChild(_loading);
            var _loc1_:Rectangle = _loading.getBounds(_loading);
            if(_loc1_.width <= 0 || _loc1_.height <= 0)
            {
               return;
            }
            var _loc2_:Number = Math.min(1,PREVIEW_WIDTH / _loc1_.width,PREVIEW_HEIGHT / _loc1_.height);
            _loading.scaleX = _loading.scaleY = _loc2_;
            _loading.x = -_loc1_.width * _loc2_ / 2 - _loc1_.x * _loc2_;
            _loading.y = -_loc1_.height * _loc2_ / 2 - _loc1_.y * _loc2_;
         });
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
      
      private function layoutPreview(param1:Object = null) : void
      {
         if(this._preview == null || this._text == null)
         {
            return;
         }
         this._preview.x = -BUBBLE_WIDTH / 2;
         this._preview.y = -BUBBLE_HEIGHT / 2;
         this._text.width = BUBBLE_WIDTH;
         this._text.x = this._preview.x;
         this._text.y = this._preview.y + (BUBBLE_HEIGHT - this._text.height) / 2;
         this._ready = true;
         this.clearLoading();
         this._preview.visible = true;
         this._text.visible = true;
      }
      
      private function clearRender() : void
      {
         ++this._generation;
         this._ready = false;
         this.clearLoading();
         if(this._preview != null)
         {
            this._preview.visible = false;
         }
         if(this._text != null)
         {
            this._text.visible = false;
         }
         if(this._render != null)
         {
            this._render.dispose();
         }
         this._render = null;
      }
   }
}

