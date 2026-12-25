// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic
{
   public class Pcv4Logics implements IPcv4Logic
   {
      
      private var _AND_:Boolean;
      
      private var _logics:Array;
      
      public function Pcv4Logics(param1:Boolean, param2:Array)
      {
         super();
         this._AND_ = param1;
         this._logics = param2;
      }
      
      public function get logics() : Array
      {
         return this._logics;
      }
      
      public function using() : Boolean
      {
         return true;
      }
      
      public function output(param1:*) : Boolean
      {
         var input:* = param1;
         if(this._logics.filter(function(param1:IPcv4Logic, ... rest):Boolean
         {
            return param1.using();
         }).length == 0)
         {
            return true;
         }
         if(this._AND_)
         {
            return this._logics.every(function(param1:IPcv4Logic, ... rest):Boolean
            {
               return !param1.using() || param1.output(input);
            });
         }
         return this._logics.some(function(param1:IPcv4Logic, ... rest):Boolean
         {
            return param1.using() && param1.output(input);
         });
      }
      
      public function pushLogic(param1:IPcv4Logic) : Pcv4Logics
      {
         this._logics.push(param1);
         return this;
      }
   }
}

