// src/react-window.d.ts
declare module "react-window" {
  import { ComponentType, CSSProperties } from "react";

  type ListProps = {
    height: number;
    itemCount: number;
    itemSize: number;
    width: number;
    children: ({
      index,
      style,
    }: {
      index: number;
      style: CSSProperties;
    }) => JSX.Element;
  };

  export const FixedSizeList: ComponentType<ListProps>;
}
