// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene
{
   import flash.events.Event;
   
   public final class SceneManagerEvent extends Event
   {
      
      public static const LOAD_SCENE_FAIL:String = "onLoadSceneFail";
      
      public static const ON_LOADING_SCENE:String = "onLoadingScene";
      
      public static const SCENE_PRERENDER:String = "onScenePreRender";
      
      public static const SCENE_RENDER:String = "onSceneRender";
      
      public static const SCENE_REMOVE_LOADER:String = "onSceneRemoveLoader";
      
      public static const SCENE_INITED:String = "onSceneInited";
      
      public static const SCENE_CONSTRUCTED:String = "onSceneConstructed";
      
      public static const SCENE_OPENED:String = "onSceneOpened";
      
      public static const TASK_SCENE_INITED:String = "onTaskSceneInited";
      
      public static const UNLOAD_SCENE:String = "onUnloadScene";
      
      public static const DISPOSED_SCENE:String = "onDisposedScene";
      
      public static const GAME_INITED:String = "onGameInited";
      
      public static const ALREADY_IN_SCENE:String = "alreadyInScene";
      
      public static const GAME_OVER:String = "onGameOver";
      
      public static const UNLOAD_GAME:String = "onUnloadGame";
      
      public static const UNLOAD_GAME_SUCC:* = "onUnloadGameSucc";
      
      public static const SUSPEND_STATE_CHANGED:String = "SuspendStateChanged";
      
      public static const SCENE_OBJECT_ADD_COMPLETE:String = "onSceneObjectAddComplete";
      
      public var params:Object;
      
      public function SceneManagerEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
         if(this.params == null)
         {
            param2 = {};
         }
      }
   }
}

