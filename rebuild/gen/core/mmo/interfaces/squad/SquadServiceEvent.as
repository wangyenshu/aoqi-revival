// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   import flash.events.Event;
   
   public class SquadServiceEvent extends Event
   {
      
      public static const onJoinSquad:String = "onJoinSquad";
      
      public static const onLeaveSquad:String = "onLeaveSquad";
      
      public static const onMemberJoin:String = "onMemberJoin";
      
      public static const onMemberLeave:String = "onMemberLeave";
      
      public static const onApplyCreateSquad:String = "onApplyCreateSquad";
      
      public static const onCreateSquad:String = "onCreateSquad";
      
      public static const onGetOtherSquadInfo:String = "onGetOtherSquadInfo";
      
      public static const onSendJoinApplication:String = "onSendJoinApplication";
      
      public static const onSendInvition:String = "onSendInvition";
      
      public static const onDeleteMember:String = "onDeleteMember";
      
      public static const onAuthorizMember:String = "onAuthorizMember";
      
      public static const onSearchSquadById:String = "onSearchSquadById";
      
      public static const onSearchAllSquad:String = "onSearchAllSquad";
      
      public static const onReplyInvition:String = "onReplyInvition";
      
      public static const onAuditJoinApplication:String = "onAuditJoinApplication";
      
      public static const onReceiveSquadTalkMessage:String = "onReceiveSquadTalkMessage";
      
      public static const onReceiveSquadPanelMsg:String = "onReceiveSquadPanelMsg";
      
      public static const onSquadMsgUpdate:String = "onSquadMsgUpdate";
      
      public static const onGetAllMembersOfOtherSquad:String = "onGetAllMembersOfOtherSquad";
      
      public static const onIsTeamNameExists:String = "onIsTeamNameExists";
      
      public static const onModifySlogan:String = "onModifySlogan";
      
      public static const onMyselfLeave:String = "onMyselfLeave";
      
      public var params:Object;
      
      public function SquadServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

