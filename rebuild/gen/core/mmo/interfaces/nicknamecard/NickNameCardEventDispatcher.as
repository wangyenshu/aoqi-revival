// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.nicknamecard
{
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   
   public class NickNameCardEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:NickNameCardEventDispatcher;
      
      public function NickNameCardEventDispatcher(param1:IEventDispatcher = null)
      {
         super(param1);
      }
      
      public static function getInstance() : NickNameCardEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new NickNameCardEventDispatcher();
         }
         return _instance;
      }
   }
}

