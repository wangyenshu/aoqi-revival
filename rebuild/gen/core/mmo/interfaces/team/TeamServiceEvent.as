// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.team
{
   import flash.events.Event;
   
   public class TeamServiceEvent extends Event
   {
      
      public static const onJoinTeam:String = "onJoinTeam";
      
      public static const onLeaveTeam:String = "onLeaveTeam";
      
      public static const onMemberJoin:String = "onMemberJoin";
      
      public static const onMemberLeave:String = "onMemberLeave";
      
      public static const onTeamChange:String = "onTeamChange";
      
      public static const onAppointLeader:String = "onAppointLeader";
      
      public static const onAllInitedRoom:String = "onAllInitedRoom";
      
      public static const onFormationChange:String = "onFormationChange";
      
      public static const onPlayBattle:String = "onBattle";
      
      public var params:Object;
      
      public function TeamServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

