// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble.identity
{
   public final class ChatBubbleIdentityFactory
   {
      
      public function ChatBubbleIdentityFactory()
      {
         super();
      }
      
      public static function create(param1:String) : IChatBubbleIdentity
      {
         var _loc2_:String = param1 == null ? "" : param1.split("$")[0];
         switch(_loc2_)
         {
            case "VIP":
               return new ChatBubbleVipIdentity();
            case "YEAR_VIP":
               return new ChatBubbleYearVipIdentity();
            case "BAIXING":
               return new ChatBubbleBaixingIdentity();
            default:
               return null;
         }
      }
   }
}

