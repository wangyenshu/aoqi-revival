// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.text
{
   import com.fairygui.GLoader;
   import com.fairygui.GObject;
   import com.fairygui.LoaderFillType;
   import flash.display.DisplayObject;
   
   public class RichTextObjectFactory implements IRichTextObjectFactory
   {
      
      public var pool:Array;
      
      public function RichTextObjectFactory()
      {
         super();
         this.pool = [];
      }
      
      public function createObject(param1:String, param2:int, param3:int) : DisplayObject
      {
         var _loc4_:GLoader = null;
         if(this.pool.length > 0)
         {
            _loc4_ = this.pool.pop();
         }
         else
         {
            _loc4_ = new GLoader();
            _loc4_.fill = LoaderFillType.ScaleFree;
         }
         _loc4_.url = param1;
         _loc4_.setSize(param2,param3);
         return _loc4_.displayObject;
      }
      
      public function freeObject(param1:DisplayObject) : void
      {
         var _loc2_:GLoader = GLoader(GObject.cast(param1));
         _loc2_.url = null;
         this.pool.push(_loc2_);
      }
   }
}

