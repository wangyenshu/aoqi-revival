// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.chatemoji
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.chat.IChatMaterialRender;
   
   public interface IChatEmojiService extends IMaterialService
   {
      
      function renderEmoji(param1:Object, param2:int, param3:ApplicationDomain = null, param4:Object = null) : IChatMaterialRender;
      
      function getAllExpressions() : Array;
      
      function hasObtained(param1:int) : Boolean;
      
      function canUse(param1:int) : Boolean;
   }
}

