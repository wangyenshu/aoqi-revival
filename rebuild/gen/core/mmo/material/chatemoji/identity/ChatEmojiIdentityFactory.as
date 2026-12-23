// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatemoji.identity
{
   public final class ChatEmojiIdentityFactory
   {
      
      public function ChatEmojiIdentityFactory()
      {
         super();
      }
      
      public static function create(param1:String) : IChatEmojiIdentity
      {
         var _loc2_:String = param1 == null ? "" : param1.split("$")[0];
         switch(_loc2_)
         {
            case "VIP":
               return new ChatEmojiVipIdentity();
            case "YEAR_VIP":
               return new ChatEmojiYearVipIdentity();
            case "BAIXING":
               return new ChatEmojiBaixingIdentity();
            default:
               return null;
         }
      }
   }
}

