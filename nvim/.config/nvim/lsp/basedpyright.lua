return {
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "standard",
        -- 開いているファイルだけ解析する（ワークスペース全体を解析するとメモリを大量に使う）
        diagnosticMode = "openFilesOnly",
      },
    },
  },
}
