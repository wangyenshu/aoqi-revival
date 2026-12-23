// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   public class TwoInt
   {
      
      public var i:int;
      
      public var j:int;
      
      public function TwoInt(param1:int, param2:int)
      {
         super();
         this.i = param1;
         this.j = param2;
      }
      
      public function add(param1:TwoInt) : TwoInt
      {
         this.i += param1.i;
         this.j += param1.j;
         return this;
      }
      
      public function multi(param1:int) : TwoInt
      {
         this.i *= param1;
         this.j *= param1;
         return this;
      }
      
      public function clone() : TwoInt
      {
         return new TwoInt(this.i,this.j);
      }
   }
}

