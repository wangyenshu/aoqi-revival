// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.chatbubble.IChatBubbleService;
   import mmo.material.MaterialViewCacher;
   import mmo.material.ViewCreatorBase;
   
   internal class ChatBubbleCreator extends ViewCreatorBase
   {
      
      private var _service:IChatBubbleService;
      
      public function ChatBubbleCreator(param1:IChatBubbleService)
      {
         super(MaterialTypes.CHAT_BUBBLE);
         this._service = param1;
      }
      
      override public function getView(param1:int, param2:Function = null, param3:* = null, param4:int = 0, param5:int = 0, param6:Boolean = true, param7:ApplicationDomain = null, param8:MovieClip = null) : MaterialViewContainer
      {
         var _loc9_:ApplicationDomain = param7 == null ? MaterialViewCacher.instance.getCache(MaterialTypes.CHAT_BUBBLE) : param7;
         return new ChatBubbleItemView(param1,this._service,_loc9_,param4,param5,param6,param2,param3);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var targetDomain:ApplicationDomain = null;
         var completed:DisplayObject = null;
         var id:int = param1;
         var callback:Function = param2;
         var thisObj:* = param3;
         var domain:ApplicationDomain = param4;
         targetDomain = domain == null ? MaterialViewCacher.instance.getCache(MaterialTypes.CHAT_BUBBLE) : domain;
         new ChatBubbleItemView(id,this._service,targetDomain,60,60,true,function(param1:MaterialViewContainer):void
         {
            completed = param1;
            if(callback != null)
            {
               callback.apply(thisObj,[id,param1,targetDomain]);
            }
         },null);
         return completed;
      }
   }
}

