// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chatemoji
{
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   
   public class ChatEmoji extends Material
   {
      
      public var sendMode:String;
      
      public var conditionType:String;
      
      public var conditionParam:String;
      
      public var playerVisible:Boolean;
      
      public var linkObtain:String;
      
      public var groupId:String;
      
      public var displaySize:Number;
      
      public function ChatEmoji(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:Boolean, param9:String, param10:Number, param11:String)
      {
         super(param1,MaterialTypes.CHAT_EMOJI,param2,0,0,false,1,false,1,param3,param4);
         this.sendMode = param5 != null && param5.toUpperCase() == ChatEmojiTypes.STANDALONE ? ChatEmojiTypes.STANDALONE : ChatEmojiTypes.INLINE;
         var _loc12_:String = param6 == null ? "" : param6.toLowerCase();
         this.conditionType = _loc12_ == ChatEmojiTypes.DEFAULT || _loc12_ == ChatEmojiTypes.IDENTITY ? _loc12_ : ChatEmojiTypes.MATERIAL;
         this.conditionParam = _loc12_ == ChatEmojiTypes.IDENTITY && param7 != null ? param7 : "";
         this.playerVisible = param8;
         this.groupId = param9;
         this.displaySize = isFinite(param10) && param10 > 0 ? param10 : 0;
         this.linkObtain = param11 == null ? "" : param11.replace(/^\s+|\s+$/g,"");
      }
   }
}

