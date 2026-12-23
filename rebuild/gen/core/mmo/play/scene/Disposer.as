// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.net.LocalConnection;
   import mmo.common.DisplayUtil;
   
   public class Disposer
   {
      
      public static const instance:Disposer = new Disposer();
      
      public function Disposer()
      {
         super();
      }
      
      public function tryDisposeResources() : void
      {
         try
         {
            new LocalConnection().connect("aola");
            new LocalConnection().connect("aola");
         }
         catch(er:Error)
         {
         }
      }
      
      public function dispose(param1:DisplayObjectContainer) : void
      {
         var _loc3_:DisplayObject = null;
         DisplayUtil.stopAndRemove(param1);
         var _loc2_:int = param1.numChildren - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = DisplayObjectContainer(param1).getChildAt(_loc2_);
            this.disposeChild(_loc3_);
            _loc2_--;
         }
      }
      
      private function disposeChild(param1:DisplayObject) : void
      {
         var _loc2_:int = 0;
         var _loc3_:DisplayObject = null;
         if(param1 == null)
         {
            return;
         }
         if(param1 is DisplayObjectContainer)
         {
            _loc2_ = DisplayObjectContainer(param1).numChildren - 1;
            while(_loc2_ >= 0)
            {
               _loc3_ = DisplayObjectContainer(param1).getChildAt(_loc2_);
               this.disposeChild(_loc3_);
               _loc2_--;
            }
         }
         if(param1.parent != null)
         {
            param1.parent.removeChild(param1);
         }
      }
   }
}

