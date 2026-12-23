// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble.identity
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.vip.IVipService;
   
   public final class ChatBubbleYearVipIdentity implements IChatBubbleIdentity
   {
      
      public function ChatBubbleYearVipIdentity()
      {
         super();
      }
      
      public function accepts(param1:String) : Boolean
      {
         return param1 == "YEAR_VIP";
      }
      
      public function hasObtained(param1:String) : Boolean
      {
         var vip:IVipService = null;
         var parameter:String = param1;
         if(!this.accepts(parameter) || ServiceContainer.instance == null)
         {
            return false;
         }
         try
         {
            vip = ServiceContainer.getService(IVipService) as IVipService;
            if(vip == null)
            {
               return false;
            }
            return vip.isYearVip();
         }
         catch(error:Error)
         {
            return false;
         }
      }
   }
}

