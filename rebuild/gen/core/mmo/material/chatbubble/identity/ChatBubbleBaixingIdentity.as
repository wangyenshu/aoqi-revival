// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chatbubble.identity
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.vip.IVipService;
   
   public final class ChatBubbleBaixingIdentity implements IChatBubbleIdentity
   {
      
      public function ChatBubbleBaixingIdentity()
      {
         super();
      }
      
      public function accepts(param1:String) : Boolean
      {
         if(param1 == null || !/^BAIXING(\$[1-9][0-9]*)?$/.test(param1))
         {
            return false;
         }
         var _loc2_:Array = param1.split("$");
         return _loc2_.length == 1 || Number(_loc2_[1]) <= int.MAX_VALUE;
      }
      
      public function hasObtained(param1:String) : Boolean
      {
         var vip:IVipService = null;
         var parts:Array = null;
         var minimum:int = 0;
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
            parts = parameter.split("$");
            minimum = parts.length == 1 ? 0 : int(parts[1]);
            return Boolean(vip.isBaixingHuiyuan) && vip.baiXingLevel >= minimum;
         }
         catch(error:Error)
         {
            return false;
         }
      }
   }
}

