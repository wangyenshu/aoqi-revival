// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.friendshipcollection
{
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.UserMaterial;
   
   public interface IFriendshipCollectionService extends IMaterialService
   {
      
      function getNewCollection(param1:int, param2:String, param3:Number) : UserMaterial;
   }
}

