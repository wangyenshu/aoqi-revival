// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatemoji
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   import mmo.interfaces.material.chatemoji.ChatEmoji;
   
   internal final class ChatEmojiItemView extends MaterialViewContainer implements IDispose
   {
      
      private var _definition:ChatEmoji;
      
      private var _domain:ApplicationDomain;
      
      private var _render:IChatMaterialRender;
      
      private var _targetWidth:Number;
      
      private var _targetHeight:Number;
      
      private var _callback:Function;
      
      private var _thisObject:*;
      
      private var _started:Boolean;
      
      private var _disposed:Boolean;
      
      public function ChatEmojiItemView(param1:int, param2:ChatEmoji, param3:ApplicationDomain, param4:int, param5:int, param6:Boolean, param7:Function, param8:*)
      {
         super(param1,"flash.display.Sprite","",null,null,param4,param5,false,param3);
         this._definition = param2;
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
         this._render = new ChatEmojiRender(this,this._definition,this._domain,{
            "width":this._targetWidth,
            "height":this._targetHeight,
            "icon":true,
            "onReady":function(param1:IChatMaterialRender):void
            {
               complete();
            },
            "onError":function(param1:Error):void
            {
               complete();
            }
         });
         if(this._disposed)
         {
            this._render.dispose();
            this._render = null;
         }
      }
      
      private function complete() : void
      {
         if(this._disposed)
         {
            return;
         }
         var _loc1_:Function = this._callback;
         var _loc2_:* = this._thisObject;
         this._callback = null;
         this._thisObject = null;
         if(_loc1_ != null)
         {
            _loc1_.apply(_loc2_,[this]);
         }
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
         this._definition = null;
         this._domain = null;
         if(this._render != null)
         {
            this._render.dispose();
         }
         this._render = null;
      }
   }
}

