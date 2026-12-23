// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.ext
{
   import flash.events.EventDispatcher;
   
   public class TaskExtServiceBase extends EventDispatcher implements ITaskExtService
   {
      
      protected var resInitiallerDefines:Array = [];
      
      protected var initiallers:Array = [];
      
      public function TaskExtServiceBase()
      {
         super();
      }
      
      public function init() : void
      {
         var _loc1_:Class = null;
         var _loc2_:IResourceInitialler = null;
         for each(_loc1_ in this.resInitiallerDefines)
         {
            _loc2_ = IResourceInitialler(new _loc1_());
            _loc2_.init();
            this.initiallers.push(_loc2_);
         }
         this.dispatchEvent(new TaskExtServiceEvent(TaskExtServiceEvent.onInited));
      }
      
      public function clear() : void
      {
         var _loc1_:IResourceInitialler = null;
         for each(_loc1_ in this.initiallers)
         {
            _loc1_.dispose();
         }
         this.initiallers = null;
      }
   }
}

