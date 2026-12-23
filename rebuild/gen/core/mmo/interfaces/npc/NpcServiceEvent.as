// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.npc
{
   import flash.events.Event;
   
   public class NpcServiceEvent extends Event
   {
      
      public static const onInitedNpc:String = "onInitedNpc";
      
      public static const ON_END_NPC_TALK:String = "ON_END_NPC_TALK";
      
      public static const ON_START_NPC_TALK:String = "ON_BEGIN_NPC_TALK";
      
      public static const ON_TASK_NPC_ADD:String = "onTaskNpcAdd";
      
      public static const ON_NPC_VIEW_CHANGE:String = "ON_NPC_VIEW_CHANGE";
      
      public static const ON_NPC_DIALOG_CHANGE:String = "ON_NPC_DIALOG_CHANGE";
      
      private var _params:Object;
      
      public function NpcServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

