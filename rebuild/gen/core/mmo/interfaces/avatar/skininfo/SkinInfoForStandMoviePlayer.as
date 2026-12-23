// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar.skininfo
{
   import mmo.interfaces.avatar.ActionInfo;
   import mmo.interfaces.avatar.SkinInfo;
   
   public class SkinInfoForStandMoviePlayer extends SkinInfo
   {
      
      public function SkinInfoForStandMoviePlayer()
      {
         super();
      }
      
      override public function get haveStandMovie() : Boolean
      {
         return true;
      }
      
      override protected function getActionInfo() : Array
      {
         return [ActionInfo.getStandMovieIntance("ddzn",0),ActionInfo.getStandMovieIntance("uuzn",1),ActionInfo.getStandMovieIntance("ldzn",2),ActionInfo.getStandMovieIntance("rdzn",3),ActionInfo.getStandMovieIntance("llzn",4),ActionInfo.getStandMovieIntance("rrzn",5),ActionInfo.getStandMovieIntance("luzn",6),ActionInfo.getStandMovieIntance("ruzn",7),ActionInfo.getInstance("ddwn",0,4,3),ActionInfo.getInstance("uuwn",1,4,3),ActionInfo.getInstance("ldwn",2,4,3),ActionInfo.getInstance("rdwn",3,4,3),ActionInfo.getInstance("llwn",4,4,3),ActionInfo.getInstance("rrwn",5,4,3),ActionInfo.getInstance("luwn",6,4,3),ActionInfo.getInstance("ruwn",7,4,3),ActionInfo.getStandMovieIntance("lddn",8),ActionInfo.getStandMovieIntance("rddn",9),ActionInfo.getStandMovieIntance("ludn",10),ActionInfo.getStandMovieIntance("rudn",11),ActionInfo.getInstance("ddsn",12,1,0),ActionInfo.getInstance("uusn",13,1,0),ActionInfo.getInstance("ldsn",14,1,0),ActionInfo.getInstance("rdsn",15,1,0),ActionInfo.getInstance("lusn",16,1,0),ActionInfo
         .getInstance("rusn",17,1,0),ActionInfo.getInstance("ddzf",18,2,3),ActionInfo.getInstance("uuzf",19,2,3),ActionInfo.getInstance("ldzf",20,2,3),ActionInfo.getInstance("rdzf",21,2,3),ActionInfo.getInstance("llzf",22,2,3),ActionInfo.getInstance("rrzf",23,2,3),ActionInfo.getInstance("luzf",24,2,3),ActionInfo.getInstance("ruzf",25,2,3),ActionInfo.getInstance("ddwf",18,2,3),ActionInfo.getInstance("uuwf",19,2,3),ActionInfo.getInstance("ldwf",20,2,3),ActionInfo.getInstance("rdwf",21,2,3),ActionInfo.getInstance("llwf",22,2,3),ActionInfo.getInstance("rrwf",23,2,3),ActionInfo.getInstance("luwf",24,2,3),ActionInfo.getInstance("ruwf",25,2,3),ActionInfo.getInstance("lddf",8,1,0),ActionInfo.getInstance("rddf",9,1,0),ActionInfo.getInstance("ludf",10,1,0),ActionInfo.getInstance("rudf",11,1,0),ActionInfo.getInstance("ddsf",12,1,0),ActionInfo.getInstance("uusf",13,1,0),ActionInfo.getInstance("ldsf",14,1,0),ActionInfo.getInstance("rdsf",15,1,0),ActionInfo.getInstance("lusf",16,1,0),ActionInfo.getInstance("rusf"
         ,17,1,0),ActionInfo.getStandMovieIntance("ddzr",26),ActionInfo.getStandMovieIntance("uuzr",27),ActionInfo.getStandMovieIntance("ldzr",28),ActionInfo.getStandMovieIntance("rdzr",29),ActionInfo.getStandMovieIntance("llzr",30),ActionInfo.getStandMovieIntance("rrzr",31),ActionInfo.getStandMovieIntance("luzr",32),ActionInfo.getStandMovieIntance("ruzr",33),ActionInfo.getInstance("ddwr",26,2,3),ActionInfo.getInstance("uuwr",27,2,3),ActionInfo.getInstance("ldwr",28,2,3),ActionInfo.getInstance("rdwr",29,2,3),ActionInfo.getInstance("llwr",30,2,3),ActionInfo.getInstance("rrwr",31,2,3),ActionInfo.getInstance("luwr",32,2,3),ActionInfo.getInstance("ruwr",33,2,3),ActionInfo.getStandMovieIntance("lddr",8),ActionInfo.getStandMovieIntance("rddr",9),ActionInfo.getStandMovieIntance("ludr",10),ActionInfo.getStandMovieIntance("rudr",11),ActionInfo.getInstance("ddsr",12,1,0),ActionInfo.getInstance("uusr",13,1,0),ActionInfo.getInstance("ldsr",14,1,0),ActionInfo.getInstance("rdsr",15,1,0),ActionInfo.getInstance("lusr"
         ,16,1,0),ActionInfo.getInstance("rusr",17,1,0)];
      }
   }
}

