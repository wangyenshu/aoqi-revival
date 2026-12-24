// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.ZipReader;
   import flash.utils.ByteArray;
   
   public class ZipUIPackageReader implements IUIPackageReader
   {
      
      private var _desc:ZipReader;
      
      private var _files:ZipReader;
      
      public function ZipUIPackageReader(param1:ByteArray, param2:ByteArray)
      {
         super();
         this._desc = new ZipReader(param1);
         if(Boolean(param2) && Boolean(param2.length))
         {
            this._files = new ZipReader(param2);
         }
         else
         {
            this._files = this._desc;
         }
      }
      
      public function readDescFile(param1:String) : String
      {
         var _loc2_:ByteArray = this._desc.getEntryData(param1);
         var _loc3_:String = _loc2_.readUTFBytes(_loc2_.length);
         _loc2_.clear();
         return _loc3_;
      }
      
      public function readResFile(param1:String) : ByteArray
      {
         return this._files.getEntryData(param1);
      }
   }
}

