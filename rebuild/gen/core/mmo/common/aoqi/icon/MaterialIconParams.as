// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.icon
{
   import mmo.loader.CompactDomain;
   
   public class MaterialIconParams
   {
      
      public var type:Number = -1;
      
      public var id:Number = -1;
      
      public var num:Number = -1;
      
      public var width:Number = 90;
      
      public var domain:CompactDomain = null;
      
      public var extraNumStr:String = null;
      
      public var needTips:Boolean = false;
      
      public var needName:Boolean = false;
      
      public function MaterialIconParams(param1:Object = null)
      {
         super();
         if(Boolean(param1))
         {
            this.type = param1.type;
            this.id = param1.id;
            this.num = param1.num;
            this.width = param1.width;
            this.domain = param1.domain;
            this.extraNumStr = param1.extraNumStr;
            this.needTips = param1.needTips;
            this.needName = param1.needName;
         }
      }
   }
}

