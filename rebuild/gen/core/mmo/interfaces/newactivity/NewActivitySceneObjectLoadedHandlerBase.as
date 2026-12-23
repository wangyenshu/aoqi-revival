// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.newactivity
{
   import flash.display.InteractiveObject;
   
   public class NewActivitySceneObjectLoadedHandlerBase implements INewActivitySceneObjectLoadedHandler
   {
      
      public function NewActivitySceneObjectLoadedHandlerBase()
      {
         super();
      }
      
      final public function onGetRes(param1:InteractiveObject) : void
      {
         this.afterGetRes(param1);
      }
      
      final public function disposeRes() : void
      {
         this.afterDisposeRes();
      }
      
      protected function afterGetRes(param1:InteractiveObject) : void
      {
      }
      
      protected function afterDisposeRes() : void
      {
      }
   }
}

