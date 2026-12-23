// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chat
{
   import mmo.interfaces.IDispose;
   
   public final class ChatMaterialRenderScope implements IDispose
   {
      
      private var _items:Array = [];
      
      private var _disposed:Boolean;
      
      public function ChatMaterialRenderScope()
      {
         super();
      }
      
      private static function release(param1:*) : void
      {
         if(param1 is Function)
         {
            Function(param1)();
         }
         else if(param1 is IDispose)
         {
            IDispose(param1).dispose();
         }
      }
      
      public function add(param1:*) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this._disposed)
         {
            release(param1);
         }
         else
         {
            this._items.push(param1);
         }
      }
      
      public function dispose() : void
      {
         if(this._disposed)
         {
            return;
         }
         this._disposed = true;
         var _loc1_:Array = this._items;
         this._items = [];
         var _loc2_:int = _loc1_.length - 1;
         while(_loc2_ >= 0)
         {
            try
            {
               release(_loc1_[_loc2_]);
            }
            catch(ignored:Error)
            {
            }
            _loc2_--;
         }
      }
   }
}

