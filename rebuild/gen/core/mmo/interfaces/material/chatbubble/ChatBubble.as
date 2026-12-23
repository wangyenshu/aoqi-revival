// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chatbubble
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class ChatBubble extends Material
   {
      
      public var linkObtain:String;
      
      public var playerVisible:Boolean;
      
      public var conditionType:String;
      
      public var conditionParam:String = "";
      
      public var ownBubbleId:int;
      
      public var fontColor:String;
      
      public var linkColor:String;
      
      public var glowColor:String;
      
      public var conditionItemId:int = 0;
      
      public var conditionItemQuantity:int = 1;
      
      public function ChatBubble(param1:int, param2:String, param3:String, param4:String, param5:String, param6:int, param7:String, param8:String, param9:Boolean, param10:String, param11:String, param12:String)
      {
         super(param1,MaterialTypes.CHAT_BUBBLE,param2,0,0,false,1,false,1,param4,param5);
         this.linkObtain = param3 == null ? "" : param3.replace(/^\s+|\s+$/g,"");
         this.ownBubbleId = param6;
         this.playerVisible = param9;
         var _loc13_:String = param7 == null ? "" : param7.toLowerCase();
         this.conditionType = ChatBubbleTypes.MATERIAL;
         if(_loc13_ == ChatBubbleTypes.DEFAULT || _loc13_ == ChatBubbleTypes.IDENTITY)
         {
            this.conditionType = _loc13_;
         }
         if(_loc13_ == ChatBubbleTypes.IDENTITY)
         {
            this.conditionParam = param8 == null ? "" : param8;
         }
         else if(_loc13_ == ChatBubbleTypes.ITEM)
         {
            this.applyItemCondition(param8);
         }
         this.fontColor = normalizeColor(param10);
         this.linkColor = normalizeColor(param11);
         this.glowColor = normalizeColor(param12);
      }
      
      private static function normalizeColor(param1:String) : String
      {
         return param1 != null && /^[0-9A-Fa-f]{6}$/.test(param1) ? param1.toUpperCase() : "";
      }
      
      private function applyItemCondition(param1:String) : void
      {
         if(param1 == null || !/^4:[1-9][0-9]*:[1-9][0-9]*$/.test(param1))
         {
            return;
         }
         var _loc2_:Array = param1.split(":");
         if(Number(_loc2_[1]) > int.MAX_VALUE || Number(_loc2_[2]) > int.MAX_VALUE)
         {
            return;
         }
         this.conditionType = ChatBubbleTypes.ITEM_IDENTITY;
         this.conditionParam = param1;
         this.conditionItemId = int(_loc2_[1]);
         this.conditionItemQuantity = int(_loc2_[2]);
      }
      
      override public function get isOnline() : Boolean
      {
         return this.linkObtain != "";
      }
   }
}

