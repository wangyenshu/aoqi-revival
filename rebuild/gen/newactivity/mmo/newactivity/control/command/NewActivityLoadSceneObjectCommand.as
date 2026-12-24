// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.control.command
{
   import mmo.common.utils.dt.GodMode;
   import mmo.newactivity.control.NewActivityControl;
   import mmo.newactivity.data.NewActivitySceneObjectInfo;
   import mmo.newactivity.uitl.NewActivityUtil;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class NewActivityLoadSceneObjectCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _control:NewActivityControl;
      
      private var _isSceneDispose:Boolean = false;
      
      public function NewActivityLoadSceneObjectCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         param1 = param1;
         this._control = param1["control"];
         if(GodMode.isThat(GodMode.STATE_MASK_SCENE_OBJECT))
         {
            return;
         }
         this.loadSceneObjectAndAddToScene();
      }
      
      private function loadSceneObjectAndAddToScene() : void
      {
         var _loc3_:NewActivitySceneObjectInfo = null;
         var _loc1_:String = NewActivityUtil.getCurrentSceneName();
         var _loc2_:Array = this._control.model.getCurrentSceneObjectList(_loc1_);
         for each(_loc3_ in _loc2_)
         {
            if(this._isSceneDispose)
            {
               return;
            }
            if(!_loc3_.isExternalCall())
            {
               this._isSceneDispose = !_loc3_.loadAndAddSceneObject(this._control.sceneDomain);
            }
         }
      }
   }
}

