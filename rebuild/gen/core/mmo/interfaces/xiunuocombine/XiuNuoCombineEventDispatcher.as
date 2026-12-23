// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.xiunuocombine
{
   import flash.events.EventDispatcher;
   
   public class XiuNuoCombineEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:XiuNuoCombineEventDispatcher;
      
      public function XiuNuoCombineEventDispatcher(param1:SingletonEnforcer)
      {
         super();
         if(param1 == null)
         {
            throw new Error("需要通过调用getInstance静态方法获取实例！");
         }
      }
      
      public static function getInstance() : XiuNuoCombineEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new XiuNuoCombineEventDispatcher(new SingletonEnforcer());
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
