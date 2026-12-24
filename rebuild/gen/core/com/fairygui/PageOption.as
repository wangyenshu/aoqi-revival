// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   public class PageOption
   {
      
      private var _controller:Controller;
      
      private var _id:String;
      
      public function PageOption()
      {
         super();
      }
      
      public function set controller(param1:Controller) : void
      {
         this._controller = param1;
      }
      
      public function set index(param1:int) : void
      {
         this._id = this._controller.getPageId(param1);
      }
      
      public function set name(param1:String) : void
      {
         this._id = this._controller.getPageIdByName(param1);
      }
      
      public function get index() : int
      {
         if(Boolean(this._id))
         {
            return this._controller.getPageIndexById(this._id);
         }
         return -1;
      }
      
      public function get name() : String
      {
         if(Boolean(this._id))
         {
            return this._controller.getPageNameById(this._id);
         }
         return null;
      }
      
      public function clear() : void
      {
         this._id = null;
      }
      
      public function set id(param1:String) : void
      {
         this._id = param1;
      }
      
      public function get id() : String
      {
         return this._id;
      }
   }
}

