// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   public interface HomeLandMapObjectDefine
   {
      
      function get type() : int;
      
      function get id() : int;
      
      function get name() : String;
      
      function get column() : int;
      
      function get row() : int;
      
      function get style() : int;
      
      function get maxOwnNum() : int;
      
      function get needHomeLandLevel() : int;
      
      function get goodsType() : int;
      
      function get diamond() : int;
      
      function get diamond4Vip() : int;
      
      function get hlb() : int;
      
      function get hlb4Vip() : int;
      
      function get maxLevel() : int;
      
      function level(param1:int) : HomeLandMapObjectLevelDefine;
   }
}

