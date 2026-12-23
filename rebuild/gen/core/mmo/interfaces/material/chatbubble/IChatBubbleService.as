// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chatbubble
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   
   public interface IChatBubbleService extends IMaterialService
   {
      
      function renderBubble(param1:Object, param2:int, param3:ApplicationDomain = null, param4:Object = null) : IChatMaterialRender;
      
      function get defaultBubbleId() : int;
      
      function getBubbleById(param1:int) : ChatBubble;
      
      function getAllBubbles(param1:Boolean = false) : Array;
      
      function getConditionItemQuantity(param1:int) : Number;
      
      function hasObtained(param1:int) : Boolean;
      
      function canUse(param1:int) : Boolean;
   }
}

