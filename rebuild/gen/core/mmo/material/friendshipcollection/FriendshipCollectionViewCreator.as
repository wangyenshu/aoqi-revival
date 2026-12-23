// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.friendshipcollection
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FriendshipCollectionViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.friendshipcollection.view";
      
      private static const VIEW_URL:String = "friendshipcollection/view";
      
      public function FriendshipCollectionViewCreator()
      {
         super(MaterialTypes.FRIENDSHIP_COLLECTION);
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_PREFIX + param1;
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL + param1;
      }
   }
}

