// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.MovieClip;
   import mmo.common.DisplayUtil;
   
   public class BaseAvatarContainer extends MovieClip
   {
      
      public function BaseAvatarContainer()
      {
         super();
      }
      
      override public function stop() : void
      {
         DisplayUtil.toSpecialFrame(this);
      }
   }
}

