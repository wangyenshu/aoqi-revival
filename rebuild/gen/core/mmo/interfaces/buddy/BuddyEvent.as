// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddy
{
   import flash.events.Event;
   
   public class BuddyEvent extends Event
   {
      
      public static const BUDDY_LIST_CONSTRUCT:String = "onBuddyListConstruct";
      
      public static const BUDDY_LIST_UPDATE:String = "onBuddyListUpdate";
      
      public static const BUDDY_LIST_ERROR:String = "onBuddyListError";
      
      public static const BLOCK_LIST_UPDATE:String = "onBlockListUpdate";
      
      public static const BUDDY_ADDED:String = "onBuddyAdded";
      
      public static const BUDDY_REMOVED:String = "onBuddyRemoved";
      
      public static const BUDDY_ERROR:String = "onBuddyError";
      
      public static const BUDDY_PERMISSION_UPDATE:String = "onBuddyPermission";
      
      public static const BUDDY_PERMISSION_ACCEPTED:String = "onBuddyPermissionAccepted";
      
      public static const CLOSE_BUDDY_LIST:String = "onCloseBuddyList";
      
      public static const GET_LOCATION_BACK:String = "onLocateBuddyBack";
      
      public static const CHANGE_GROUP:String = "change_group";
      
      public static const OPEN_HANDLE_ADD_FRIEND_PANEL:String = "openHandleAddFriendPanel";
      
      public static const BUDDY_BE_VIP:String = "buddy_be_vip";
      
      public static const CLOSE_FRIEND_REQUEST:String = "close_friend_request";
      
      public static const CLOSE_FRIEND_ADDED:String = "close_friend_added";
      
      public static const CLOSE_FRIEND_REMOVED:String = "close_friend_removed";
      
      public static const CLOSE_FRIEND_ONLINE:String = "close_friend_online";
      
      public static const GET_TAG:String = "get_tag";
      
      public static const SPECIAL_FRIEND_REQUEST:String = "special_frined_request";
      
      public static const SPECIAL_FRIEND_ADDED:String = "special_friend_added";
      
      public static const SPECIAL_FRIEND_REFUSE:String = "special_friend_refuse";
      
      public static const SPECIAL_FRIEND_REMOVED:String = "special_friend_removed";
      
      public static const SPECIAL_FRIEND_UPDATE:String = "special_friend_update";
      
      public static const GET_FRIENDSHIP_POINT:String = "get_friendship_point";
      
      public static const MY_SIGN_CHANGE:String = "my_sign_change";
      
      public static const SPECAIL_FRIEND_ADD_SUCC:String = "special_friend_add_succ";
      
      public var params:Object;
      
      public function BuddyEvent(param1:String, param2:Object = null)
      {
         super(param1,bubbles,cancelable);
         this.params = param2;
      }
   }
}

