// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.usercardskin
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class UserCardSkinCreator extends ViewCreatorBase
   {
      
      public function UserCardSkinCreator(param1:Boolean = false)
      {
         super(MaterialTypes.USERCARD_SKIN);
         this.viewPrefix = param1 ? "mmo.usercard.skin.TinyView_" : "mmo.usercard.skin.IconView_";
         this.viewUrl = param1 ? "usercard/skin/tiny/usercard_tiny_" : "usercard/skin/icon/usercard_icon_";
      }
   }
}

