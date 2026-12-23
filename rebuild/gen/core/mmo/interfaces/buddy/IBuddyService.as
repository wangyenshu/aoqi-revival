// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddy
{
   import flash.display.DisplayObjectContainer;
   import mmo.interfaces.IInitService;
   
   public interface IBuddyService extends IInitService
   {
      
      function getBuddyList() : Array;
      
      function getBlockList() : Array;
      
      function get blockListState() : String;
      
      function getCloseFriendList() : Array;
      
      function getBuddy(param1:String) : Buddy;
      
      function isBlock(param1:String) : Boolean;
      
      function setBuddyBlockStatus(param1:String, param2:Boolean) : void;
      
      function setBuddyBlockStatusWithCallback(param1:String, param2:Boolean, param3:Function, param4:Function = null) : void;
      
      function isBuddy(param1:String) : Boolean;
      
      function checkMyBuddyQuantity() : Boolean;
      
      function setBuddyGroup(param1:String, param2:int) : void;
      
      function sendAddBuddyRequest(param1:String) : *;
      
      function seedGetBuddyLocation(param1:String) : void;
      
      function seedGetBuddyLocationWithCallback(param1:String, param2:Function) : void;
      
      function sendBuddyPermissionResponse(param1:Boolean, param2:String) : void;
      
      function removeBuddy(param1:String) : void;
      
      function removeBuddyBatch(param1:Array) : void;
      
      function isOnline(param1:String) : Boolean;
      
      function isCloseFriend(param1:String) : Boolean;
      
      function hasOpenCloseFriendOnlineRemind() : Boolean;
      
      function getBuddyPermissionList() : Array;
      
      function getBuddyPermissionAcceptedList() : Array;
      
      function sendCloseFriendRequest(param1:String) : void;
      
      function handleCloseFriendRequest(param1:String, param2:int) : void;
      
      function sayHi(param1:String, param2:String) : void;
      
      function setOnlineRemindState(param1:Boolean) : void;
      
      function getTag() : void;
      
      function deleteCloseFriend(param1:String) : void;
      
      function canGetTag() : Boolean;
      
      function hasGetTag() : Boolean;
      
      function showBuddyRequestPanel() : void;
      
      function showBuddyRequestAcceptedPanel(param1:String, param2:Boolean = true) : void;
      
      function showBecomeCloseFriendPanel(param1:String) : void;
      
      function showBlockCloseFriendPanel(param1:String) : void;
      
      function showCloseFriendIntroducePanel() : void;
      
      function showCloseFriendLimitPanel() : void;
      
      function showCloseFriendSayHiPanel(param1:String) : void;
      
      function showCloseValueIntroducePanel() : void;
      
      function showCloseValueRecordPanel(param1:String) : void;
      
      function showHandleCloseFriendRequestPanel(param1:String, param2:String, param3:String) : void;
      
      function showHasRemoveCloseFriendPanel(param1:String) : void;
      
      function showRemoveCloseFriendPanel(param1:String) : void;
      
      function showBeSpecialFriendPanel(param1:Buddy) : void;
      
      function showSpecialFriendRequestPanel(param1:String, param2:int, param3:String, param4:String, param5:String) : void;
      
      function showSpecialFriendRefusePanel(param1:String) : void;
      
      function showMyRelativeNetworkPanel() : void;
      
      function showSpecialFriendTabPanel(param1:int = 0) : void;
      
      function showSpecialFriendRemove(param1:String) : void;
      
      function getSpecialFriendList(param1:int) : Array;
      
      function getAllSpecialFriend() : Array;
      
      function playAddSpecialFriendMov(param1:int) : void;
      
      function getTypeLabelByGroupId(param1:int, param2:DisplayObjectContainer, param3:Number = 0, param4:Number = 0, param5:Number = 1, param6:Boolean = true) : void;
      
      function getTypeLabelByBuddyType(param1:int, param2:DisplayObjectContainer, param3:Number = 0, param4:Number = 0, param5:Number = 1, param6:Boolean = true) : void;
      
      function getMyActiveDays() : int;
      
      function getMySign() : String;
      
      function setMySign(param1:String) : void;
      
      function getRecentContactsList() : Array;
      
      function getAndUpdateBuddySign(param1:Function = null) : void;
      
      function loadBuddyQQIconUrl(param1:Function = null) : void;
      
      function showClosedValueRank() : void;
   }
}

