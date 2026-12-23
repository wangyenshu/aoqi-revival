// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import flash.events.Event;
   
   public class TaskEvent extends Event
   {
      
      public static const ON_HUA_HUA_PANEL_SHOW:String = "ON_HUA_HUA_PANEL_SHOW";
      
      public static const ON_TACTICALZONE_MOV_FINISH:String = "ON_TACTICALZONE_MOV_FINISH";
      
      public static const ON_BUDDY_TASK_ADD:String = "ON_BUDDY_TASK_ADD";
      
      public static const ON_BUDDY_TASK_REMOVE:String = "ON_BUDDY_TASK_REMOVE";
      
      public static const ON_TITLE_TASK_ADD:String = "ON_TITLE_TASK_ADD";
      
      public static const ON_USER_TASK_UPDATE:String = "ON_USER_TASK_UPDATE";
      
      public static const ON_USER_TASK_ADD:String = "ON_USER_TASK_ADD";
      
      public static const ON_USER_TASK_FINISH:String = "ON_USER_TASK_FINISH";
      
      public static const ON_USER_TASK_DROP:String = "ON_USER_TASK_DROP";
      
      public static const ON_FINISH_MOVIE_SHOW:String = "ON_FINISH_MOVIE_SHOW";
      
      public static const ON_CLIENT_STEP:String = "ON_CLIENT_STEP";
      
      public static const ON_PET_FOLLOW:String = "ON_PET_FOLLOW";
      
      public static const ON_CLIENT_START:String = "ON_CLIENT_START";
      
      public static const ON_SINGLE_NPC_INITED:String = "ON_SINGLE_NPC_INITED";
      
      public static const ON_TASK_ACTION:String = "ON_TASK_ACTION";
      
      public static const ON_GET_TASKS:String = "ON_GET_TASKS";
      
      public static const ON_BONUS_PANEL_CLOSE:* = "ON_BONUS_PANEL_CLOSE";
      
      public static const ON_TASK_TIPS_PANEL_CLOSE:* = "ON_TASK_TIPS_PANEL_CLOSE";
      
      public static const ON_TASK_RESET:* = "ON_TASK_RESET";
      
      public static const ON_TASKPANEL_CHANGE:String = "ON_TASKPANEL_CHANGE";
      
      public static const UPDATE_NPC_IN_SAME_SCENE:String = "UPDATE_NPC_IN_SAME_SCENE";
      
      private var _params:Object;
      
      public function TaskEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      override public function clone() : Event
      {
         return new TaskEvent(this.type,this.params);
      }
      
      override public function toString() : String
      {
         return formatToString("TaskEvent","type","bubbles","cancelable","eventPhase","params");
      }
   }
}

