// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.tianyancombine
{
   import flash.events.EventDispatcher;
   
   public class TianYanCombineEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:TianYanCombineEventDispatcher;
      
      public function TianYanCombineEventDispatcher(param1:SingletonEnforcer)
      {
         super();
         if(param1 == null)
         {
            throw new Error("需要通过调用getInstance静态方法获取实例！");
         }
      }
      
      public static function getInstance() : TianYanCombineEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new TianYanCombineEventDispatcher(new SingletonEnforcer());
         }
         return _instance;
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
