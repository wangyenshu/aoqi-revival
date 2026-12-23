// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.frameparallel
{
   import mmo.common.event.EnterFrameManager;
   
   public class FrameParallelManager
   {
      
      private var max:int;
      
      private var count:int = 0;
      
      public function FrameParallelManager(param1:int)
      {
         super();
         if(param1 < 1)
         {
            throw new Error("最大并发量必须大于1");
         }
         this.max = param1;
         EnterFrameManager.instance.registerFun(this.onEnterFrame);
      }
      
      private function onEnterFrame() : void
      {
         this.count = 0;
      }
      
      public function executable() : Boolean
      {
         if(this.count < this.max)
         {
            ++this.count;
            return true;
         }
         return false;
      }
      
      public function dispose() : void
      {
         EnterFrameManager.instance.removeFun(this.onEnterFrame);
      }
   }
}

